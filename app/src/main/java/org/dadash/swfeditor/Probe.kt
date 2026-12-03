package org.dadash.swfeditor

import android.util.Log
import java.io.ByteArrayInputStream
import java.io.InputStream

object Probe {

    private fun def(t: Class<*>): Any? = when (t.name) {
        "boolean" -> false
        "int" -> 0
        "long" -> 0L
        "double" -> 0.0
        "float" -> 0f
        "short" -> 0.toShort()
        "byte" -> 0.toByte()
        "char" -> ' '
        else -> null
    }

    fun run(bytes: ByteArray): String {
        val sb = StringBuilder()
        fun p(s: String) { sb.append(s).append('\n') }
        fun nm(c: Class<*>): String = if (c.simpleName.isNotEmpty()) c.simpleName else c.name
        fun safe(label: String, verbose: Boolean = false, block: () -> Unit) {
            try { block() } catch (t: Throwable) {
                p("  [$label] " + t.javaClass.name + ": " + t.message)
                if (verbose) p(Log.getStackTraceString(t))
            }
        }

        p("=== 1) محیط ART ===")
        for (n in listOf(
            "java.awt.image.BufferedImage",
            "javax.imageio.ImageIO",
            "javax.swing.JFrame",
            "java.beans.PropertyChangeListener"
        )) {
            try { Class.forName(n); p("موجود: $n") }
            catch (t: Throwable) { p("نبود:  $n") }
        }

        p("")
        p("=== 2) کلاس‌های هسته FFDec ===")
        var swfCls: Class<*>? = null
        for (n in listOf(
            "com.jpexs.decompiler.flash.SWF",
            "com.jpexs.decompiler.flash.abc.ABC",
            "com.jpexs.decompiler.flash.abc.ABCConstantPool",
            "com.jpexs.decompiler.flash.tags.DoABCTag",
            "com.jpexs.decompiler.flash.tags.DoABC2Tag"
        )) {
            try {
                val c = Class.forName(n)
                p("OK   $n")
                if (n == "com.jpexs.decompiler.flash.SWF") swfCls = c
            } catch (t: Throwable) {
                p("FAIL $n -> " + t.javaClass.simpleName + ": " + t.message)
            }
        }

        val c = swfCls ?: return sb.append("\nهسته لود نشد.\n").toString()

        p("")
        p("=== 3) سازنده‌های SWF ===")
        safe("ctors", true) {
            c.constructors.sortedBy { it.parameterTypes.size }.forEach {
                p("  ctor(" + it.parameterTypes.joinToString(",") { t -> nm(t) } + ")")
            }
        }

        p("")
        p("=== 4) باز کردن فایل ===")
        var opened: Any? = null
        safe("open", true) {
            val ctor = c.constructors.filter {
                it.parameterTypes.isNotEmpty() &&
                it.parameterTypes[0] == InputStream::class.java
            }.minByOrNull { it.parameterTypes.size }
            if (ctor == null) { p("  ctor با InputStream نبود"); return@safe }
            val args = ctor.parameterTypes.mapIndexed { i, t ->
                if (i == 0) ByteArrayInputStream(bytes) else def(t)
            }.toTypedArray()
            opened = ctor.newInstance(*args)
            p("  باز شد ✅")
        }
        val swf = opened ?: return sb.append("\nباز نشد — لاگ بالا.\n").toString()

        p("")
        p("=== 5) متدهای بی‌آرگومان SWF ===")
        safe("swfMethods", true) {
            swf.javaClass.methods.filter { it.parameterTypes.isEmpty() }
                .map { it.name }.distinct().sorted().forEach { p("  $it()") }
        }

        p("")
        p("=== 6) تگ‌ها ===")
        var tags: List<Any> = emptyList()
        safe("getTags", true) {
            val m = swf.javaClass.methods.firstOrNull {
                it.name == "getTags" && it.parameterTypes.isEmpty()
            }
            if (m == null) { p("  getTags نبود"); return@safe }
            tags = (m.invoke(swf) as? Iterable<*>)?.filterNotNull() ?: emptyList()
            p("  تعداد: " + tags.size)
            val counts = LinkedHashMap<String, Int>()
            for (t in tags) {
                val k = t.javaClass.simpleName
                counts[k] = (counts[k] ?: 0) + 1
            }
            counts.entries.sortedByDescending { it.value }
                .forEach { p("  " + it.key + " x" + it.value) }
        }

        p("")
        p("=== 7) تگ‌های ABC ===")
        for (t in tags) {
            val cn = t.javaClass.name
            if (!cn.contains("abc", ignoreCase = true)) continue
            p("  -> $cn")
            safe("getABC", true) {
                val gm = t.javaClass.methods.firstOrNull {
                    it.name == "getABC" && it.parameterTypes.isEmpty()
                }
                if (gm == null) { p("    getABC نبود"); return@safe }
                val abc = gm.invoke(t) ?: run { p("    getABC null داد"); return@safe }
                p("    ABC: " + abc.javaClass.name)
                safe("abcFields") {
                    abc.javaClass.fields.forEach { p("      field " + it.name + " : " + nm(it.type)) }
                }
                safe("abcMethods") {
                    abc.javaClass.methods.filter { it.parameterTypes.isEmpty() }
                        .map { it.name }.distinct().sorted().forEach { p("      $it()") }
                }
            }
        }
        return sb.toString()
    }
}
