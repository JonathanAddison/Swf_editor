package dev.flashforge.app

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.ContentValues
import android.content.Context
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.io.PrintWriter
import java.io.StringWriter
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.CountDownLatch
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.locks.ReentrantLock

/**
 * Crash-resilient diagnostics for FlashForge.
 *
 * Callers (including the Compose/UI thread) only enqueue a line; they never touch the disk.
 * One daemon thread owns every file operation:
 *
 *  - lines are written to app-private storage in batches through a stream that stays open. A
 *    plain write() reaches the kernel immediately, so the data survives a crash, ANR kill or
 *    force-stop of the process without an fsync per line (the old fsync-per-line, taken under a
 *    global lock on the UI thread, was a major source of jank on slow eMMC storage);
 *  - the public Downloads/FlashForge copy (MediaStore on Android 10+) receives one batched
 *    append at most every [MIRROR_INTERVAL_MS], instead of one content-provider round trip per
 *    line;
 *  - the queue is bounded; when it overflows, low-priority INFO lines are dropped and counted.
 *
 * A crashing thread drains the queue itself under the same lock and syncs the log, so the FATAL
 * record is on disk before the previous uncaught-exception handler runs.
 */
internal object DiagnosticLogger {
    private sealed class Entry
    private class LineEntry(val timeMs: Long, val tag: String, val message: String) : Entry()
    private class TaskEntry(val action: () -> Unit) : Entry()

    private val queue = LinkedBlockingQueue<Entry>()
    private val queuedChars = AtomicInteger(0)
    private val droppedLines = AtomicInteger(0)
    private val initialized = AtomicBoolean(false)
    private val writerStartLock = Any()
    @Volatile private var writerThread: Thread? = null

    /** Guards every field below it and all file streams. Taken by the writer and by a crashing thread. */
    private val ioLock = ReentrantLock()
    private var appContext: Context? = null
    private var internalFile: File? = null
    private var internalStream: FileOutputStream? = null
    private var activeOperationFile: File? = null
    private var mirrorFailureReported = false
    private var crashHandlerInstalled = false
    private var lastMirrorAtMs = 0L
    private val pending = StringBuilder()
    private val mirrorBuffer = ByteArrayOutputStream()
    private val timeFormat = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSSZ", Locale.US)

    @Volatile private var downloadUri: Uri? = null
    @Volatile private var legacyDownloadFile: File? = null
    @Volatile private var downloadLabel: String = "Downloads/FlashForge (initializing)"

    /** Cheap on purpose: only paths are computed here; all I/O happens on the writer thread. */
    fun initialize(context: Context) {
        if (!initialized.compareAndSet(false, true)) return
        val app = context.applicationContext
        val directory = File(app.filesDir, "flashforge/diagnostics")
        val stamp = timestampForFile()
        ioLock.lock()
        try {
            appContext = app
            internalFile = File(directory, "FlashForge-$stamp.log")
            activeOperationFile = File(directory, "active-operation.txt")
            installCrashHandlerLocked()
        } finally {
            ioLock.unlock()
        }
        ensureWriterAlive()
        enqueueTask { runInitLocked(app, directory, stamp) }
    }

    fun info(event: String, message: String) = enqueueLine("INFO", "$event: ${message.take(MAX_MESSAGE_CHARS)}")
    fun warn(event: String, message: String) = enqueueLine("WARN", "$event: ${message.take(MAX_MESSAGE_CHARS)}")

    fun exception(event: String, failure: Throwable, extra: String = "") {
        val stack = StringWriter().also { writer -> failure.printStackTrace(PrintWriter(writer)) }.toString()
        val message = buildString {
            if (extra.isNotBlank()) append(extra).append('\n')
            append("type=").append(failure.javaClass.name)
            append(" message=").append(failure.message ?: "<no message>")
            append("\n").append(stack.take(MAX_STACK_CHARS))
        }
        enqueueLine("ERROR", "$event: ${message.take(MAX_MESSAGE_CHARS)}")
    }

    fun beginOperation(name: String) {
        if (!initialized.get()) return
        val startedAt = System.currentTimeMillis()
        enqueueTask {
            val marker = activeOperationFile
            if (marker != null) runCatching {
                FileOutputStream(marker, false).use { output ->
                    output.write("$name started=$startedAt\n".toByteArray(Charsets.UTF_8))
                }
            }
            emitLocked(startedAt, "OP_BEGIN", name)
        }
    }

    fun endOperation(name: String, result: String) {
        if (!initialized.get()) return
        val at = System.currentTimeMillis()
        enqueueTask {
            emitLocked(at, "OP_END", "$name result=$result")
            activeOperationFile?.delete()
        }
    }

    fun enableLegacyDownloads(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q || !initialized.get()) return
        val app = context.applicationContext
        enqueueTask { enableLegacyDownloadsLocked(app) }
    }

    fun locationLabel(): String = downloadLabel

    /**
     * Pushes buffered lines to the public Downloads copy. With [timeoutMs] > 0 the caller waits
     * (bounded) until the writer has done so; with 0 the request is fire-and-forget.
     */
    fun flush(timeoutMs: Long = 0L) {
        if (!initialized.get()) return
        val latch = if (timeoutMs > 0L) CountDownLatch(1) else null
        enqueueTask {
            mirrorNowLocked()
            latch?.countDown()
        }
        if (latch != null) {
            try {
                latch.await(timeoutMs, TimeUnit.MILLISECONDS)
            } catch (_: InterruptedException) {
                Thread.currentThread().interrupt()
            }
        }
    }

    // -------------------------------------------------------------------------
    // Producer side (any thread, never blocks on I/O)
    // -------------------------------------------------------------------------

    private fun enqueueLine(tag: String, message: String) {
        if (!initialized.get()) return
        val length = message.length
        // Warnings and errors may use twice the budget so they survive an INFO flood.
        val budget = if (tag == "INFO") MAX_QUEUED_CHARS else MAX_QUEUED_CHARS * 2
        if (queuedChars.get() + length > budget) {
            droppedLines.incrementAndGet()
            return
        }
        queuedChars.addAndGet(length)
        ensureWriterAlive()
        queue.add(LineEntry(System.currentTimeMillis(), tag, message))
    }

    private fun enqueueTask(action: () -> Unit) {
        ensureWriterAlive()
        queue.add(TaskEntry(action))
    }

    private fun ensureWriterAlive() {
        val current = writerThread
        if (current != null && current.isAlive) return
        synchronized(writerStartLock) {
            val again = writerThread
            if (again != null && again.isAlive) return
            val thread = Thread({ writerLoop() }, "FlashForge-Diagnostics")
            thread.isDaemon = true
            thread.priority = Thread.NORM_PRIORITY - 1
            writerThread = thread
            thread.start()
        }
    }

    // -------------------------------------------------------------------------
    // Consumer side (writer thread, or a crashing thread)
    // -------------------------------------------------------------------------

    private fun writerLoop() {
        val batch = ArrayList<Entry>(64)
        while (true) {
            try {
                val waitMs = mirrorWaitMs()
                val first = if (waitMs > 0L) queue.poll(waitMs, TimeUnit.MILLISECONDS) else queue.take()
                if (first != null) {
                    batch.add(first)
                    queue.drainTo(batch, MAX_BATCH - 1)
                }
                ioLock.lock()
                try {
                    processEntriesLocked(batch)
                    mirrorIfDueLocked()
                } finally {
                    ioLock.unlock()
                }
            } catch (interrupted: InterruptedException) {
                return
            } catch (failure: Throwable) {
                runCatching { android.util.Log.e(TAG, "Diagnostics writer failure", failure) }
            } finally {
                batch.clear()
            }
        }
    }

    private fun mirrorWaitMs(): Long {
        ioLock.lock()
        try {
            if (mirrorBuffer.size() == 0) return 0L
            return (lastMirrorAtMs + MIRROR_INTERVAL_MS - nowMs()).coerceAtLeast(1L)
        } finally {
            ioLock.unlock()
        }
    }

    private fun processEntriesLocked(entries: List<Entry>) {
        for (entry in entries) {
            when (entry) {
                is LineEntry -> {
                    queuedChars.addAndGet(-entry.message.length)
                    emitLocked(entry.timeMs, entry.tag, entry.message)
                }
                is TaskEntry -> {
                    flushPendingLocked()
                    try {
                        entry.action()
                    } catch (failure: Throwable) {
                        runCatching { android.util.Log.e(TAG, "Diagnostics task failed", failure) }
                    }
                }
            }
        }
        val dropped = droppedLines.getAndSet(0)
        if (dropped > 0) {
            emitLocked(System.currentTimeMillis(), "WARN", "LOG_DROPPED: $dropped diagnostic line(s) were discarded because the writer queue was full")
        }
        flushPendingLocked()
    }

    private fun emitLocked(timeMs: Long, tag: String, message: String) {
        pending.append(timeFormat.format(Date(timeMs))).append(" [").append(tag).append("] ").append(message).append('\n')
    }

    private fun flushPendingLocked() {
        if (pending.isEmpty()) return
        val bytes = pending.toString().toByteArray(Charsets.UTF_8)
        pending.setLength(0)
        if (pending.capacity() > 512 * 1024) pending.trimToSize()
        writeInternalLocked(bytes)
        if (downloadUri != null || legacyDownloadFile != null) mirrorBuffer.write(bytes, 0, bytes.size)
    }

    private fun writeInternalLocked(bytes: ByteArray) {
        try {
            val file = internalFile ?: return
            var stream = internalStream
            if (stream == null) {
                file.parentFile?.mkdirs()
                stream = FileOutputStream(file, true)
                internalStream = stream
            }
            stream.write(bytes)
        } catch (failure: Throwable) {
            runCatching { android.util.Log.e(TAG, "Internal diagnostics write failed", failure) }
            runCatching { internalStream?.close() }
            internalStream = null // reopened by the next write
        }
    }

    private fun mirrorIfDueLocked() {
        val size = mirrorBuffer.size()
        if (size == 0) return
        if (size >= MIRROR_MAX_BYTES || nowMs() - lastMirrorAtMs >= MIRROR_INTERVAL_MS) mirrorNowLocked()
    }

    private fun mirrorNowLocked() {
        lastMirrorAtMs = nowMs()
        if (mirrorBuffer.size() == 0) return
        val bytes = mirrorBuffer.toByteArray()
        mirrorBuffer.reset()
        try {
            val context = appContext
            val uri = downloadUri
            val legacyFile = legacyDownloadFile
            when {
                context != null && uri != null -> {
                    context.contentResolver.openOutputStream(uri, "wa")?.use { output ->
                        output.write(bytes)
                        output.flush()
                    } ?: throw IllegalStateException("MediaStore returned no output stream")
                }
                legacyFile != null -> {
                    FileOutputStream(legacyFile, true).use { output -> output.write(bytes) }
                }
            }
        } catch (failure: Throwable) {
            recordMirrorFailureLocked(failure)
        }
    }

    private fun recordMirrorFailureLocked(failure: Throwable) {
        downloadUri = null
        legacyDownloadFile = null
        downloadLabel = "Internal app storage (Downloads mirror failed)"
        mirrorBuffer.reset()
        if (!mirrorFailureReported) {
            mirrorFailureReported = true
            emitLocked(System.currentTimeMillis(), "WARN", "DOWNLOADS_WRITE_FAILED: ${failure.javaClass.simpleName}: ${failure.message}; internal log remains available")
            runCatching { android.util.Log.e(TAG, "Downloads mirror failed", failure) }
        }
    }

    // -------------------------------------------------------------------------
    // One-time start-up work (runs on the writer thread)
    // -------------------------------------------------------------------------

    private fun runInitLocked(app: Context, directory: File, stamp: String) {
        if (!directory.exists() && !directory.mkdirs()) {
            android.util.Log.e(TAG, "Could not create internal diagnostics directory: $directory")
        }
        preparePublicDestinationLocked(app, stamp)
        inspectPreviousProcessExitsLocked(app, directory)

        val unfinished = activeOperationFile?.takeIf { it.isFile }?.readTextSafe()
        if (!unfinished.isNullOrBlank()) {
            emitLocked(System.currentTimeMillis(), "RECOVERY", "Previous process ended while operation was active: $unfinished. This can indicate a crash, force-stop, or OS termination.")
            activeOperationFile?.delete()
        }

        val packageInfo = runCatching { app.packageManager.getPackageInfo(app.packageName, 0) }.getOrNull()
        @Suppress("DEPRECATION")
        val versionCode = packageInfo?.versionCode ?: -1
        emitLocked(
            System.currentTimeMillis(),
            "SESSION_START",
            "app=${app.packageName} version=${packageInfo?.versionName ?: "unknown"} versionCode=$versionCode sdk=${Build.VERSION.SDK_INT} device=${Build.MANUFACTURER}/${Build.MODEL} android=${Build.VERSION.RELEASE} downloads=$downloadLabel",
        )
    }

    private fun preparePublicDestinationLocked(context: Context, stamp: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, "FlashForge-$stamp.log")
                    put(MediaStore.MediaColumns.MIME_TYPE, "text/plain")
                    put(MediaStore.MediaColumns.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/FlashForge")
                    put(MediaStore.MediaColumns.IS_PENDING, 0)
                }
                downloadUri = context.contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                if (downloadUri != null) {
                    downloadLabel = "Downloads/FlashForge/FlashForge-$stamp.log"
                    return
                }
                mirrorFailureReported = true
                emitLocked(System.currentTimeMillis(), "WARN", "DOWNLOADS_CREATE_FAILED: MediaStore returned no URI; internal log retained")
            } catch (failure: Throwable) {
                mirrorFailureReported = true
                emitLocked(System.currentTimeMillis(), "WARN", "DOWNLOADS_CREATE_FAILED: ${failure.javaClass.simpleName}: ${failure.message}")
            }
            downloadLabel = "Internal app storage (Downloads mirror unavailable)"
            return
        }

        // Legacy Android 8/9: write to the public Downloads folder only when the
        // app already has the pre-scoped-storage WRITE_EXTERNAL_STORAGE grant.
        try {
            if (context.checkSelfPermission(android.Manifest.permission.WRITE_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED) {
                val directory = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), "FlashForge")
                if ((directory.isDirectory || directory.mkdirs()) && directory.isDirectory) {
                    legacyDownloadFile = File(directory, "FlashForge-$stamp.log")
                    downloadLabel = "Downloads/FlashForge/FlashForge-$stamp.log"
                    return
                }
            }
        } catch (_: Throwable) {
            // Fall back to the private log; do not make app startup depend on storage.
        }
        downloadLabel = "Internal app storage (grant storage access on Android 8/9 to mirror Downloads)"
    }

    private fun enableLegacyDownloadsLocked(context: Context) {
        if (legacyDownloadFile != null) return
        if (context.checkSelfPermission(android.Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) return
        try {
            val directory = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), "FlashForge")
            check((directory.isDirectory || directory.mkdirs()) && directory.isDirectory) { "Could not create public Downloads/FlashForge" }
            val file = File(directory, internalFile?.name ?: "FlashForge-diagnostics.log")
            internalFile?.takeIf { it.isFile }?.inputStream()?.use { input ->
                FileOutputStream(file, false).use { output -> input.copyTo(output) }
            }
            legacyDownloadFile = file
            downloadLabel = "Downloads/FlashForge/${file.name}"
            emitLocked(System.currentTimeMillis(), "INFO", "Legacy Downloads mirror enabled; existing internal diagnostics copied")
        } catch (failure: Throwable) {
            emitLocked(System.currentTimeMillis(), "WARN", "LEGACY_DOWNLOADS_ENABLE_FAILED: ${failure.javaClass.simpleName}: ${failure.message}")
        }
    }

    /**
     * Android 11+ keeps structured reasons for a process that died before it could
     * run the Java uncaught-exception handler (ANR, native crash, low memory, signal).
     */
    private fun inspectPreviousProcessExitsLocked(context: Context, directory: File) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        val marker = File(directory, "last-exit-timestamp.txt")
        val lastSeen = marker.readTextSafe()?.trim()?.toLongOrNull() ?: 0L
        val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager ?: return
        val exits = runCatching {
            manager.getHistoricalProcessExitReasons(context.packageName, 0, 8)
        }.getOrElse { failure ->
            emitLocked(System.currentTimeMillis(), "WARN", "EXIT_HISTORY_READ_FAILED: ${failure.javaClass.simpleName}: ${failure.message}")
            return
        }
        var newest = lastSeen
        for (exit in exits.sortedBy { it.timestamp }) {
            if (exit.timestamp <= lastSeen) continue
            newest = maxOf(newest, exit.timestamp)
            emitLocked(
                System.currentTimeMillis(),
                "PREVIOUS_PROCESS_EXIT",
                "time=${Date(exit.timestamp)} reason=${exitReasonName(exit.reason)} code=${exit.status} pid=${exit.pid} process=${exit.processName} importance=${exit.importance} pssKb=${exit.pss} rssKb=${exit.rss} description=${exit.description ?: ""}",
            )
            runCatching {
                exit.traceInputStream?.use { input ->
                    val trace = input.readBounded(MAX_EXIT_TRACE_BYTES).toString(Charsets.UTF_8)
                    if (trace.isNotBlank()) emitLocked(System.currentTimeMillis(), "PREVIOUS_PROCESS_TRACE", trace)
                }
            }.onFailure { failure ->
                emitLocked(System.currentTimeMillis(), "WARN", "EXIT_TRACE_READ_FAILED: ${failure.javaClass.simpleName}: ${failure.message}")
            }
        }
        if (newest > lastSeen) {
            runCatching {
                FileOutputStream(marker, false).use { output ->
                    output.write(newest.toString().toByteArray(Charsets.UTF_8))
                }
            }
        }
    }

    private fun exitReasonName(reason: Int): String = when (reason) {
        ApplicationExitInfo.REASON_ANR -> "ANR"
        ApplicationExitInfo.REASON_CRASH -> "JAVA_CRASH"
        ApplicationExitInfo.REASON_CRASH_NATIVE -> "NATIVE_CRASH"
        ApplicationExitInfo.REASON_LOW_MEMORY -> "LOW_MEMORY"
        ApplicationExitInfo.REASON_SIGNALED -> "SIGNAL"
        ApplicationExitInfo.REASON_USER_REQUESTED -> "USER_REQUESTED"
        ApplicationExitInfo.REASON_EXCESSIVE_RESOURCE_USAGE -> "EXCESSIVE_RESOURCE_USAGE"
        ApplicationExitInfo.REASON_DEPENDENCY_DIED -> "DEPENDENCY_DIED"
        ApplicationExitInfo.REASON_OTHER -> "OTHER"
        else -> "UNKNOWN($reason)"
    }

    private fun InputStream.readBounded(maxBytes: Int): ByteArray {
        val output = ByteArrayOutputStream()
        val buffer = ByteArray(8 * 1024)
        var remaining = maxBytes
        while (remaining > 0) {
            val count = read(buffer, 0, minOf(buffer.size, remaining))
            if (count < 0) break
            output.write(buffer, 0, count)
            remaining -= count
        }
        return output.toByteArray()
    }

    // -------------------------------------------------------------------------
    // Crash handling
    // -------------------------------------------------------------------------

    private fun installCrashHandlerLocked() {
        if (crashHandlerInstalled) return
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, failure ->
            runCatching { writeFatal(thread, failure) }
            if (previous != null) {
                previous.uncaughtException(thread, failure)
            } else {
                android.os.Process.killProcess(android.os.Process.myPid())
                kotlin.system.exitProcess(10)
            }
        }
        crashHandlerInstalled = true
    }

    /** Runs on the crashing thread: drain everything already queued, then record the crash and sync. */
    private fun writeFatal(thread: Thread, failure: Throwable) {
        val stack = StringWriter().also { failure.printStackTrace(PrintWriter(it)) }.toString()
        val locked = try {
            ioLock.tryLock(FATAL_LOCK_TIMEOUT_MS, TimeUnit.MILLISECONDS)
        } catch (_: InterruptedException) {
            false
        }
        if (!locked) return
        try {
            val drained = ArrayList<Entry>()
            queue.drainTo(drained)
            processEntriesLocked(drained)
            emitLocked(
                System.currentTimeMillis(),
                "FATAL",
                "Uncaught exception on thread=${thread.name} id=${thread.id}: ${failure.javaClass.name}: ${failure.message}",
            )
            pending.append(stack.take(MAX_STACK_CHARS)).append('\n')
            flushPendingLocked()
            mirrorNowLocked()
            runCatching { internalStream?.fd?.sync() }
        } finally {
            ioLock.unlock()
        }
    }

    private fun timestampForFile(): String = SimpleDateFormat("yyyyMMdd-HHmmss-SSS", Locale.US).format(Date())

    private fun nowMs(): Long = System.nanoTime() / 1_000_000L

    private fun File.readTextSafe(): String? = runCatching { readText(Charsets.UTF_8) }.getOrNull()

    private const val TAG = "FlashForgeDiag"
    private const val MAX_MESSAGE_CHARS = 32_000
    private const val MAX_STACK_CHARS = 48_000
    private const val MAX_EXIT_TRACE_BYTES = 192 * 1024
    private const val MAX_QUEUED_CHARS = 1_000_000
    private const val MAX_BATCH = 256
    private const val MIRROR_INTERVAL_MS = 1_500L
    private const val MIRROR_MAX_BYTES = 64 * 1024
    private const val FATAL_LOCK_TIMEOUT_MS = 1_500L
}
