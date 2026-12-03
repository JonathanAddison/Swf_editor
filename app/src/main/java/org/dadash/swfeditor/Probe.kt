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
        else -> null
    }

    fun run(bytes: ByteArray): String {
        val sb = StringBuilder()
        fun p(s: String) { sb.append(s).append('\n') }

        p("=== محیط (ART) ===")
        for (n in listOf("java.awt.image.BufferedImage", "javax.swing.JFrame")) {
            try { Class.forName(n); p("موجود: $n") }
            catch (t: Throwable) { p("نبود: $n (" + t.javaClass.simpleName + ")") }
        }

        p("")
        p("=== کلاس‌های FFDec ===")
        var swfCls: Class<*>? = null
        for (n in listOf(
            "com.jpexs.decompiler.flash.SWF",
            "com.jpexs.decompiler.flash.abc.ABC",
            "com.jpexs.decompiler.flash.abc.ABCConstantPool"
        )) {
            try {
                val c = Class.forName(n)
                p("OK  $n")
                if (n.endsWith(".SWF")) swfCls = c
                for (ct in c.constructors) {
                    p("    ctor(" + ct.parameterTypes.joinToString(",") { it.simpleName } + ")")
                }
            } catch (t: Throwable) {
                p("FAIL $n -> " + t.javaClass.name + ": " + t.message)
            }
        }

        val c = swfCls ?: return sb.append("\nهسته پیدا نشد.\n").toString()

        p("")
        p("=== باز کردن SWF ===")
        try {
            val ctor = c.constructors.filter {
                it.parameterTypes.isNotEmpty() &&
                it.parameterTypes[0] == InputStream::class.java
            }.minByOrNull { it.parameterTypes.size }
            if (ctor == null) {
                p("ctor با InputStream نبود.")
                return sb.toString()
            }
            val args = ctor.parameterTypes.mapIndexed { i, t ->
                if (i == 0) ByteArrayInputStream(bytes) else def(t)
            }.toTypedArray()
            val swf = ctor.newInstance(*args)
            p("باز شد: " + swf.javaClass.name)

            val m = swf.javaClass.methods.firstOrNull {
                it.name == "getTags" && it.parameterTypes.isEmpty()
            }
            if (m != null) {
                val tags = m.invoke(swf) as? Iterable<*>
                p("تعداد تگ: " + (tags?.count() ?: -1))
                tags?.take(400)?.forEach { p("    " + it?.javaClass?.simpleName) }
            } else {
                p("getTags نبود. متدهای موجود:")
                swf.javaClass.methods.map { it.name }.distinct().sorted()
                    .forEach { p("    $it") }
            }
        } catch (t: Throwable) {
            p("CRASH:")
            p(Log.getStackTraceString(t))
        }
        return sb.toString()
    }
}
