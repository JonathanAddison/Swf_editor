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
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.io.PrintWriter
import java.io.StringWriter
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.Executors

/**
 * Crash-resilient diagnostics for FlashForge.
 *
 * Every line is first committed to app-private storage and then mirrored to
 * Download/FlashForge through MediaStore (Android 10+). This avoids broad storage
 * permissions and keeps useful logs if the public Downloads provider temporarily fails.
 */
internal object DiagnosticLogger {
    private val guard = Any()
    private val mirrorExecutor = Executors.newSingleThreadExecutor { runnable ->
        Thread(runnable, "FlashForge-Diagnostics").apply { isDaemon = true }
    }
    @Volatile private var appContext: Context? = null
    private var internalFile: File? = null
    @Volatile private var downloadUri: Uri? = null
    @Volatile private var legacyDownloadFile: File? = null
    private var activeOperationFile: File? = null
    private var mirrorFailureReported = false
    private var crashHandlerInstalled = false
    @Volatile private var downloadLabel: String = "Downloads/FlashForge (initializing)"

    fun initialize(context: Context) {
        synchronized(guard) {
            if (internalFile != null) return
            val app = context.applicationContext
            appContext = app
            val directory = File(app.filesDir, "flashforge/diagnostics")
            if (!directory.exists() && !directory.mkdirs()) {
                android.util.Log.e(TAG, "Could not create internal diagnostics directory: $directory")
            }
            val stamp = timestampForFile()
            val file = File(directory, "FlashForge-$stamp.log")
            internalFile = file
            activeOperationFile = File(directory, "active-operation.txt")
            preparePublicDestination(app, stamp)
            inspectPreviousProcessExits(app, directory)

            val unfinished = activeOperationFile?.takeIf { it.isFile }?.readTextSafe()
            if (!unfinished.isNullOrBlank()) {
                appendLocked(formatLine("RECOVERY", "Previous process ended while operation was active: $unfinished. This can indicate a crash, force-stop, or OS termination."))
                activeOperationFile?.delete()
            }

            val packageInfo = runCatching { app.packageManager.getPackageInfo(app.packageName, 0) }.getOrNull()
            appendLocked(formatLine("SESSION_START", "app=${app.packageName} version=${packageInfo?.versionName ?: "unknown"} versionCode=${packageInfo?.versionCode ?: -1} sdk=${Build.VERSION.SDK_INT} device=${Build.MANUFACTURER}/${Build.MODEL} android=${Build.VERSION.RELEASE} downloads=$downloadLabel"))
            installCrashHandlerLocked()
        }
    }

    fun info(event: String, message: String) = write("INFO", event, message)
    fun warn(event: String, message: String) = write("WARN", event, message)

    fun exception(event: String, failure: Throwable, extra: String = "") {
        val stack = StringWriter().also { writer -> failure.printStackTrace(PrintWriter(writer)) }.toString()
        write("ERROR", event, buildString {
            if (extra.isNotBlank()) append(extra).append('\n')
            append("type=").append(failure.javaClass.name)
            append(" message=").append(failure.message ?: "<no message>")
            append("\n").append(stack.take(MAX_STACK_CHARS))
        })
    }

    fun beginOperation(name: String) {
        synchronized(guard) {
            val marker = activeOperationFile
            if (marker != null) runCatching {
                FileOutputStream(marker, false).use { output ->
                    output.write("$name started=${System.currentTimeMillis()}\n".toByteArray(Charsets.UTF_8))
                    output.fd.sync()
                }
            }
            appendLocked(formatLine("OP_BEGIN", name))
        }
    }

    fun endOperation(name: String, result: String) {
        synchronized(guard) {
            appendLocked(formatLine("OP_END", "$name result=$result"))
            activeOperationFile?.delete()
        }
    }

    fun enableLegacyDownloads(context: Context) {
        synchronized(guard) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q || legacyDownloadFile != null) return
            if (context.checkSelfPermission(android.Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) return
            runCatching {
                val directory = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), "FlashForge")
                check((directory.isDirectory || directory.mkdirs()) && directory.isDirectory) { "Could not create public Downloads/FlashForge" }
                val file = File(directory, internalFile?.name ?: "FlashForge-diagnostics.log")
                internalFile?.takeIf { it.isFile }?.inputStream()?.use { input ->
                    FileOutputStream(file, false).use { output -> input.copyTo(output); output.fd.sync() }
                }
                legacyDownloadFile = file
                downloadLabel = "Downloads/FlashForge/${file.name}"
                appendLocked(formatLine("INFO", "Legacy Downloads mirror enabled; existing internal diagnostics copied"))
            }.onFailure { failure ->
                appendLocked(formatLine("WARN", "LEGACY_DOWNLOADS_ENABLE_FAILED: ${failure.javaClass.simpleName}: ${failure.message}"))
            }
        }
    }

    fun locationLabel(): String = synchronized(guard) { downloadLabel }

    private fun write(level: String, event: String, message: String) {
        synchronized(guard) {
            if (internalFile == null) return
            appendLocked(formatLine(level, "$event: ${message.take(MAX_MESSAGE_CHARS)}"))
        }
    }

    private fun preparePublicDestination(context: Context, stamp: String) {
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
                appendLocked(formatLine("WARN", "DOWNLOADS_CREATE_FAILED: MediaStore returned no URI; internal log retained"))
            } catch (failure: Throwable) {
                mirrorFailureReported = true
                appendLocked(formatLine("WARN", "DOWNLOADS_CREATE_FAILED: ${failure.javaClass.simpleName}: ${failure.message}"))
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

    private fun appendLocked(line: String, mirrorSynchronously: Boolean = false) {
        val bytes = (line + "\n").toByteArray(Charsets.UTF_8)
        appendInternal(bytes)
        if (downloadUri == null && legacyDownloadFile == null) return

        if (mirrorSynchronously) {
            mirrorBytes(bytes)
        } else {
            // MediaStore I/O must never block the Compose/UI thread. The private
            // log is already fsynced before this queue receives the public copy.
            runCatching { mirrorExecutor.execute { mirrorBytes(bytes) } }
                .onFailure { failure -> recordMirrorFailure(failure) }
        }
    }

    private fun appendInternal(bytes: ByteArray) {
        try {
            internalFile?.let { file ->
                FileOutputStream(file, true).use { output ->
                    output.write(bytes)
                    output.fd.sync()
                }
            }
        } catch (failure: Throwable) {
            android.util.Log.e(TAG, "Internal diagnostics write failed", failure)
        }
    }

    private fun mirrorBytes(bytes: ByteArray) {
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
                    FileOutputStream(legacyFile, true).use { output ->
                        output.write(bytes)
                        output.fd.sync()
                    }
                }
            }
        } catch (failure: Throwable) {
            recordMirrorFailure(failure)
        }
    }

    private fun recordMirrorFailure(failure: Throwable) {
        synchronized(guard) {
            downloadUri = null
            legacyDownloadFile = null
            downloadLabel = "Internal app storage (Downloads mirror failed)"
            if (!mirrorFailureReported) {
                mirrorFailureReported = true
                val warning = formatLine("WARN", "DOWNLOADS_WRITE_FAILED: ${failure.javaClass.simpleName}: ${failure.message}; internal log remains available")
                appendInternal((warning + "\n").toByteArray(Charsets.UTF_8))
                android.util.Log.e(TAG, "Downloads mirror failed", failure)
            }
        }
    }

    /**
     * Android 11+ keeps structured reasons for a process that died before it could
     * run the Java uncaught-exception handler (ANR, native crash, low memory, signal).
     */
    private fun inspectPreviousProcessExits(context: Context, directory: File) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        val marker = File(directory, "last-exit-timestamp.txt")
        val lastSeen = marker.readTextSafe()?.trim()?.toLongOrNull() ?: 0L
        val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager ?: return
        val exits = runCatching {
            manager.getHistoricalProcessExitReasons(context.packageName, 0, 8)
        }.getOrElse { failure ->
            appendLocked(formatLine("WARN", "EXIT_HISTORY_READ_FAILED: ${failure.javaClass.simpleName}: ${failure.message}"))
            return
        }
        var newest = lastSeen
        for (exit in exits.sortedBy { it.timestamp }) {
            if (exit.timestamp <= lastSeen) continue
            newest = maxOf(newest, exit.timestamp)
            appendLocked(formatLine(
                "PREVIOUS_PROCESS_EXIT",
                "time=${Date(exit.timestamp)} reason=${exitReasonName(exit.reason)} code=${exit.status} pid=${exit.pid} process=${exit.processName} importance=${exit.importance} pssKb=${exit.pss} rssKb=${exit.rss} description=${exit.description ?: ""}",
            ))
            runCatching {
                exit.traceInputStream?.use { input ->
                    val trace = input.readBounded(MAX_EXIT_TRACE_BYTES).toString(Charsets.UTF_8)
                    if (trace.isNotBlank()) appendLocked(formatLine("PREVIOUS_PROCESS_TRACE", trace))
                }
            }.onFailure { failure ->
                appendLocked(formatLine("WARN", "EXIT_TRACE_READ_FAILED: ${failure.javaClass.simpleName}: ${failure.message}"))
            }
        }
        if (newest > lastSeen) {
            runCatching {
                FileOutputStream(marker, false).use { output ->
                    output.write(newest.toString().toByteArray(Charsets.UTF_8))
                    output.fd.sync()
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
        val output = java.io.ByteArrayOutputStream()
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

    private fun installCrashHandlerLocked() {
        if (crashHandlerInstalled) return
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, failure ->
            runCatching {
                synchronized(guard) {
                    appendLocked(formatLine("FATAL", "Uncaught exception on thread=${thread.name} id=${thread.id}: ${failure.javaClass.name}: ${failure.message}"), mirrorSynchronously = true)
                    val stack = StringWriter().also { failure.printStackTrace(PrintWriter(it)) }.toString()
                    appendLocked(stack.take(MAX_STACK_CHARS), mirrorSynchronously = true)
                }
            }
            if (previous != null) previous.uncaughtException(thread, failure)
            else {
                android.os.Process.killProcess(android.os.Process.myPid())
                kotlin.system.exitProcess(10)
            }
        }
        crashHandlerInstalled = true
    }

    private fun formatLine(level: String, message: String): String {
        val time = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSSZ", Locale.US).format(Date())
        return "$time [$level] $message"
    }

    private fun timestampForFile(): String = SimpleDateFormat("yyyyMMdd-HHmmss-SSS", Locale.US).format(Date())

    private fun File.readTextSafe(): String? = runCatching { readText(Charsets.UTF_8) }.getOrNull()

    private const val TAG = "FlashForgeDiag"
    private const val MAX_MESSAGE_CHARS = 32_000
    private const val MAX_STACK_CHARS = 48_000
    private const val MAX_EXIT_TRACE_BYTES = 192 * 1024
}
