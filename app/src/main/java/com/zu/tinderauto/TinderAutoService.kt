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
