package com.example.pharos

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** The "Real scam" / "False alarm" buttons on the alert and call-summary notifications. */
class FeedbackReceiver : BroadcastReceiver() {
    companion object { const val ACTION = "com.example.pharos.FEEDBACK" }

    override fun onReceive(ctx: Context, intent: Intent) {
        val callId = intent.getStringExtra("callId") ?: return
        val label = intent.getStringExtra("label") ?: return
        EngineSink.feedback(ctx.applicationContext, callId, label)
        Bridge.emit("feedback", "callId" to callId, "label" to label) // lets an open dashboard drop its own buttons
        Alerts.thanks(ctx.applicationContext)
    }
}
