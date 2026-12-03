package com.zu.tinderauto

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import android.widget.Button
import android.widget.EditText
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        val prefs = getSharedPreferences("ZuTinderPrefs", Context.MODE_PRIVATE)
        val tvStatus = findViewById<TextView>(R.id.tvStatus)
        val etMessages = findViewById<EditText>(R.id.etMessages)
        val etMinDelay = findViewById<EditText>(R.id.etMinDelay)
        val etMaxDelay = findViewById<EditText>(R.id.etMaxDelay)
        val etLimit = findViewById<EditText>(R.id.etLimit)

        val defaultMsgs = "Hey {name}! Kaise ho?\nHi {name}, profile kaafi cool lagi! Kya chal raha hai?\nHey {name}! Weekend kaisa ja raha hai?\nHi {name}! Good vibes on your profile"
        etMessages.setText(prefs.getString("messages", defaultMsgs))
        etMinDelay.setText(prefs.getInt("min_delay", 15).toString())
        etMaxDelay.setText(prefs.getInt("max_delay", 30).toString())
        etLimit.setText(prefs.getInt("max_limit", 30).toString())

        fun refreshStatus() {
            val running = prefs.getBoolean("is_running", false)
            val sent = prefs.getInt("session_sent", 0)
            tvStatus.text = "Status: ${if (running) "RUNNING" else "STOPPED"} | Session Sent: $sent"
        }
        refreshStatus()

        findViewById<Button>(R.id.btnEnableService).setOnClickListener {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
            Toast.makeText(this, "Installed Apps mein 'ZuAuto Messenger' ON karein", Toast.LENGTH_LONG).show()
        }

        findViewById<Button>(R.id.btnStart).setOnClickListener {
            val msgs = etMessages.text.toString().trim()
            if (msgs.isEmpty()) {
                Toast.makeText(this, "Kam se kam 1 message likhein", Toast.LENGTH_SHORT).show()
                return@setOnClickListener
            }

            prefs.edit()
                .putString("messages", msgs)
                .putInt("min_delay", etMinDelay.text.toString().toIntOrNull() ?: 15)
                .putInt("max_delay", etMaxDelay.text.toString().toIntOrNull() ?: 30)
                .putInt("max_limit", etLimit.text.toString().toIntOrNull() ?: 30)
                .putInt("session_sent", 0)
                .putBoolean("is_running", true)
                .apply()

            refreshStatus()

            val launchIntent = packageManager.getLaunchIntentForPackage("com.tinder")
            if (launchIntent != null) {
                startActivity(launchIntent)
                Toast.makeText(this, "Tinder mein Matches tab kholein!", Toast.LENGTH_LONG).show()
            } else {
                Toast.makeText(this, "Tinder app install nahi hai!", Toast.LENGTH_SHORT).show()
            }
        }

        findViewById<Button>(R.id.btnStop).setOnClickListener {
            prefs.edit().putBoolean("is_running", false).apply()
            refreshStatus()
            Toast.makeText(this, "Automation Stopped", Toast.LENGTH_SHORT).show()
        }

        findViewById<Button>(R.id.btnResetHistory).setOnClickListener {
            prefs.edit().remove("sent_names").putInt("session_sent", 0).apply()
            refreshStatus()
            Toast.makeText(this, "Sent History Cleared", Toast.LENGTH_SHORT).show()
        }
    }
}
