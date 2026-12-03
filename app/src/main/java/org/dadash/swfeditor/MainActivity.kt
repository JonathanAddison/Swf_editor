package org.dadash.swfeditor

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.util.Log
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class MainActivity : Activity() {
    private lateinit var log: TextView

    override fun onCreate(b: Bundle?) {
        super.onCreate(b)
        val root = LinearLayout(this)
        root.orientation = LinearLayout.VERTICAL
        root.setPadding(24, 24, 24, 24)
        log = TextView(this)
        log.textSize = 10f
        log.setTextIsSelectable(true)
        val btn = Button(this)
        btn.text = "انتخاب SWF و تست FFDec"
        btn.setOnClickListener {
            val i = Intent(Intent.ACTION_OPEN_DOCUMENT)
            i.addCategory(Intent.CATEGORY_OPENABLE)
            i.type = "*/*"
            startActivityForResult(i, 1)
        }
        val sc = ScrollView(this)
        sc.addView(log)
        root.addView(btn)
        root.addView(sc)
        setContentView(root)
        say("آماده. فایل SWF رو انتخاب کن.")
    }

    override fun onActivityResult(req: Int, res: Int, data: Intent?) {
        super.onActivityResult(req, res, data)
        if (req != 1 || res != RESULT_OK) return
        val uri = data?.data ?: return
        Thread {
            try {
                val bytes = contentResolver.openInputStream(uri)!!.use { it.readBytes() }
                say("فایل: " + bytes.size + " بایت")
                val out = Probe.run(bytes)
                runOnUiThread { log.text = out }
            } catch (t: Throwable) {
                say("خطا: " + Log.getStackTraceString(t))
            }
        }.start()
    }

    private fun say(s: String) = runOnUiThread { log.append(s + "\n") }
}
