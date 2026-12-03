#!/bin/bash
mkdir -p app/src/main/java/com/zu/tinderauto
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/res/xml
mkdir -p app/src/main/res/values
mkdir -p .github/workflows

# 1. settings.gradle
cat << 'INNER' > settings.gradle
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "ZuTinderAuto"
include ':app'
INNER

# 2. Root build.gradle
cat << 'INNER' > build.gradle
plugins {
    id 'com.android.application' version '8.3.2' apply false
    id 'org.jetbrains.kotlin.android' version '1.9.22' apply false
}
INNER

# 3. gradle.properties
cat << 'INNER' > gradle.properties
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
INNER

# 4. app/build.gradle
cat << 'INNER' > app/build.gradle
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}

android {
    namespace 'com.zu.tinderauto'
    compileSdk 34

    defaultConfig {
        applicationId "com.zu.tinderauto"
        minSdk 24
        targetSdk 34
        versionCode 1
        versionName "1.0"
    }

    buildTypes {
        release {
            minifyEnabled false
        }
    }
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = '17'
    }
}

dependencies {
    implementation 'androidx.core:core-ktx:1.12.0'
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'com.google.android.material:material:1.11.0'
}
INNER

# 5. AndroidManifest.xml
cat << 'INNER' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <queries>
        <package android:name="com.tinder" />
    </queries>

    <application
        android:allowBackup="true"
        android:label="ZuAuto Messenger"
        android:theme="@style/Theme.Material3.DayNight.NoActionBar">

        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".TinderAutoService"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE"
            android:exported="true">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService" />
            </intent-filter>
            <meta-data
                android:name="android.accessibilityservice"
                android:resource="@xml/accessibility_service_config" />
        </service>
    </application>
</manifest>
INNER

# 6. Accessibility Config XML
cat << 'INNER' > app/src/main/res/xml/accessibility_service_config.xml
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged|typeWindowContentChanged"
    android:packageNames="com.tinder"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:notificationTimeout="150"
    android:canRetrieveWindowContent="true"
    android:description="@string/accessibility_desc" />
INNER

# 7. strings.xml
cat << 'INNER' > app/src/main/res/values/strings.xml
<resources>
    <string name="app_name">ZuAuto Messenger</string>
    <string name="accessibility_desc">Automates sending personalized opener messages to new matches on Tinder.</string>
</resources>
INNER

# 8. activity_main.xml
cat << 'INNER' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:padding="20dp">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical">

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Tinder Auto Opener"
            android:textSize="24sp"
            android:textStyle="bold"
            android:layout_marginBottom="8dp" />

        <TextView
            android:id="@+id/tvStatus"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Status: Stopped | Sent: 0"
            android:textSize="14sp"
            android:layout_marginBottom="16dp" />

        <Button
            android:id="@+id/btnEnableService"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="1. Enable Accessibility Permission"
            android:layout_marginBottom="16dp" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Opener Messages (1 per line, use {name} for match name):"
            android:textStyle="bold"
            android:layout_marginBottom="6dp" />

        <EditText
            android:id="@+id/etMessages"
            android:layout_width="match_parent"
            android:layout_height="150dp"
            android:gravity="top|start"
            android:inputType="textMultiLine"
            android:padding="10dp"
            android:background="@android:drawable/edit_text"
            android:layout_marginBottom="12dp" />

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:layout_marginBottom="16dp">

            <EditText
                android:id="@+id/etMinDelay"
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:hint="Min Delay (sec)"
                android:inputType="number"
                android:text="15"
                android:layout_marginEnd="8dp" />

            <EditText
                android:id="@+id/etMaxDelay"
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:hint="Max Delay (sec)"
                android:inputType="number"
                android:text="30"
                android:layout_marginEnd="8dp" />

            <EditText
                android:id="@+id/etLimit"
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:hint="Max Limit"
                android:inputType="number"
                android:text="30" />
        </LinearLayout>

        <Button
            android:id="@+id/btnStart"
            android:layout_width="match_parent"
            android:layout_height="56dp"
            android:text="2. Save &amp; Start Auto-Message"
            android:layout_marginBottom="10dp" />

        <Button
            android:id="@+id/btnStop"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="Stop Automation"
            android:layout_marginBottom="10dp" />

        <Button
            android:id="@+id/btnResetHistory"
            style="?attr/materialButtonOutlinedStyle"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="Clear Sent History" />

    </LinearLayout>
</ScrollView>
INNER

# 9. MainActivity.kt
cat << 'INNER' > app/src/main/java/com/zu/tinderauto/MainActivity.kt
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
INNER

# 10. TinderAutoService.kt
cat << 'INNER' > app/src/main/java/com/zu/tinderauto/TinderAutoService.kt
package com.zu.tinderauto

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Toast
import kotlin.random.Random

class TinderAutoService : AccessibilityService() {

    private val handler = Handler(Looper.getMainLooper())
    private var isLoopScheduled = false
    private var justSentInChat = false
    private var currentMatchName = ""

    private val workerRunnable = object : Runnable {
        override fun run() {
            val prefs = getSharedPreferences("ZuTinderPrefs", Context.MODE_PRIVATE)
            if (!prefs.getBoolean("is_running", false)) {
                isLoopScheduled = false
                return
            }

            val root = rootInActiveWindow
            if (root != null && root.packageName?.toString() == "com.tinder") {
                val delayNextMs = processTinderScreen(root)
                handler.postDelayed(this, delayNextMs)
            } else {
                handler.postDelayed(this, 2500L)
            }
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        scheduleLoop()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        val prefs = getSharedPreferences("ZuTinderPrefs", Context.MODE_PRIVATE)
        if (prefs.getBoolean("is_running", false) && !isLoopScheduled) {
            scheduleLoop()
        }
    }

    private fun scheduleLoop() {
        isLoopScheduled = true
        handler.postDelayed(workerRunnable, 2000L)
    }

    private fun processTinderScreen(root: AccessibilityNodeInfo): Long {
        val prefs = getSharedPreferences("ZuTinderPrefs", Context.MODE_PRIVATE)
        val minDelay = prefs.getInt("min_delay", 15).coerceAtLeast(5)
        val maxDelay = prefs.getInt("max_delay", 30).coerceAtLeast(minDelay + 2)
        val maxLimit = prefs.getInt("max_limit", 30)
        val sentCount = prefs.getInt("session_sent", 0)

        if (sentCount >= maxLimit) {
            prefs.edit().putBoolean("is_running", false).apply()
            Toast.makeText(this, "Limit reached ($sentCount messages sent)!", Toast.LENGTH_LONG).show()
            return 3000L
        }

        // Check if we are inside a Chat screen (EditText present)
        val editText = findNodeByClass(root, "android.widget.EditText")
        if (editText != null) {
            if (justSentInChat) {
                justSentInChat = false
                performGlobalAction(GLOBAL_ACTION_BACK)
                val randomWait = Random.nextInt(minDelay, maxDelay + 1) * 1000L
                return randomWait
            }

            // Pick a random opener
            val rawMsgs = prefs.getString("messages", "Hey! Kaise ho?") ?: "Hey!"
            val msgList = rawMsgs.lines().map { it.trim() }.filter { it.isNotEmpty() }
            val chosenTemplate = msgList.random()
            val finalMsg = chosenTemplate.replace("{name}", currentMatchName.ifEmpty { "there" })

            // Input text into EditText
            val args = Bundle().apply {
                putCharSequence(AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE, finalMsg)
            }
            editText.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args)

            // Click Send button after short delay
            handler.postDelayed({
                val currentRoot = rootInActiveWindow ?: return@postDelayed
                val sendBtn = findSendButton(currentRoot)
                if (sendBtn != null) {
                    sendBtn.performAction(AccessibilityNodeInfo.ACTION_CLICK)
                    justSentInChat = true
                    prefs.edit().putInt("session_sent", sentCount + 1).apply()
                }
            }, 900L)

            return 2500L
        }

        // Otherwise we are on Matches / Messages list screen -> Find next unmessaged match
        justSentInChat = false
        val sentNames = prefs.getStringSet("sent_names", emptySet())?.toMutableSet() ?: mutableSetOf()
        val matchNode = findNextNewMatch(root, sentNames)

        if (matchNode != null) {
            val name = extractText(matchNode).trim()
            if (name.isNotEmpty()) {
                currentMatchName = name
                sentNames.add(name.lowercase())
                prefs.edit().putStringSet("sent_names", sentNames).apply()
            }
            clickNodeOrParent(matchNode)
            return 2500L
        }

        return 3000L
    }

    private fun findNextNewMatch(root: AccessibilityNodeInfo, sentNames: Set<String>): AccessibilityNodeInfo? {
        val recyclerViews = mutableListOf<AccessibilityNodeInfo>()
        collectNodesByClass(root, "androidx.recyclerview.widget.RecyclerView", recyclerViews)

        // Top horizontal RecyclerView on Tinder Messages tab holds New Matches
        for (rv in recyclerViews) {
            for (i in 0 until rv.childCount) {
                val child = rv.getChild(i) ?: continue
                val label = extractText(child).trim()
                if (label.isNotEmpty() &&
                    !label.equals("Likes You", ignoreCase = true) &&
                    !label.contains("Likes", ignoreCase = true) &&
                    label.length <= 25 &&
                    !sentNames.contains(label.lowercase())
                ) {
                    return child
                }
            }
        }
        return null
    }

    private fun findSendButton(root: AccessibilityNodeInfo): AccessibilityNodeInfo? {
        val byText = root.findAccessibilityNodeInfosByText("Send")
        for (node in byText) {
            if (node.isClickable) return node
            var p = node.parent
            while (p != null) {
                if (p.isClickable) return p
                p = p.parent
            }
        }
        return findNodeByContentDesc(root, "Send")
    }

    private fun findNodeByClass(node: AccessibilityNodeInfo?, className: String): AccessibilityNodeInfo? {
        if (node == null) return null
        if (node.className?.toString() == className) return node
        for (i in 0 until node.childCount) {
            val found = findNodeByClass(node.getChild(i), className)
            if (found != null) return found
        }
        return null
    }

    private fun collectNodesByClass(node: AccessibilityNodeInfo?, className: String, out: MutableList<AccessibilityNodeInfo>) {
        if (node == null) return
        if (node.className?.toString() == className) out.add(node)
        for (i in 0 until node.childCount) {
            collectNodesByClass(node.getChild(i), className, out)
        }
    }

    private fun findNodeByContentDesc(node: AccessibilityNodeInfo?, desc: String): AccessibilityNodeInfo? {
        if (node == null) return null
        if (node.contentDescription?.toString()?.contains(desc, ignoreCase = true) == true && node.isClickable) {
            return node
        }
        for (i in 0 until node.childCount) {
            val found = findNodeByContentDesc(node.getChild(i), desc)
            if (found != null) return found
        }
        return null
    }

    private fun extractText(node: AccessibilityNodeInfo?): String {
        if (node == null) return ""
        val t = node.text?.toString()
        if (!t.isNullOrBlank()) return t
        for (i in 0 until node.childCount) {
            val childText = extractText(node.getChild(i))
            if (childText.isNotEmpty()) return childText
        }
        return ""
    }

    private fun clickNodeOrParent(node: AccessibilityNodeInfo) {
        var current: AccessibilityNodeInfo? = node
        while (current != null) {
            if (current.isClickable) {
                current.performAction(AccessibilityNodeInfo.ACTION_CLICK)
                return
            }
            current = current.parent
        }
    }

    override fun onInterrupt() {
        isLoopScheduled = false
    }
}
INNER

# 11. GitHub Actions Workflow for Cloud APK Build
cat << 'INNER' > .github/workflows/build.yml
name: Build ZuTinderAuto APK

on:
  push:
    branches: [ main, master ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Set up JDK 17
        uses: actions/setup-java@v4
        with:
          java-version: '17'
          distribution: 'temurin'
      - name: Setup Gradle
        uses: gradle/actions/setup-gradle@v4
        with:
          gradle-version: '8.7'
      - name: Build Debug APK
        run: gradle assembleDebug
      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: ZuTinderAuto-debug
          path: app/build/outputs/apk/debug/app-debug.apk
INNER

echo "Project setup complete! Push to GitHub to build APK."
