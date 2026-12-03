package com.example.pharos

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager

object Alerts {
    const val STATUS = "pharos_status"
    const val ALERT = "pharos_alert"
    const val SUMMARY = "pharos_summary"
    private const val ALERT_ID = 1000
    private const val DOWN_ID = 1001
    private const val SUMMARY_ID = 1002

    /** An alert is about the call in progress, so it removes itself: it can never be mistaken for the next call. */
    const val ALERT_TTL_MS = 60_000L
    private const val DOWN_TTL_MS = 120_000L
    /** Long enough to answer "was PHAROS right?" after the call; it is also cleared when the next call starts. */
    private const val SUMMARY_TTL_MS = 30 * 60_000L
    private const val THANKS_TTL_MS = 6_000L

    /** Creates the channels, or renames them when the language changed. */
    fun ensureChannels(ctx: Context) {
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(NotificationChannel(STATUS, Lang.t(ctx, "ch_status"), NotificationManager.IMPORTANCE_LOW))
        nm.createNotificationChannel(
            NotificationChannel(ALERT, Lang.t(ctx, "ch_alert"), NotificationManager.IMPORTANCE_HIGH).apply {
                description = Lang.t(ctx, "ch_alert_desc")
                enableVibration(true)
            },
        )
        nm.createNotificationChannel(
            NotificationChannel(SUMMARY, Lang.t(ctx, "ch_summary"), NotificationManager.IMPORTANCE_LOW).apply {
                description = Lang.t(ctx, "ch_summary_desc")
            },
        )
    }

    fun openApp(ctx: Context): PendingIntent = PendingIntent.getActivity(
        ctx, 0, Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP), PendingIntent.FLAG_IMMUTABLE,
    )

    /** A button that tells the engine whether it was right ("scam" | "safe") about this call. */
    private fun action(ctx: Context, callId: String, label: String, text: String, req: Int): Notification.Action {
        val i = Intent(ctx, FeedbackReceiver::class.java).setAction(FeedbackReceiver.ACTION)
            .setData(Uri.parse("pharos://feedback/$callId/$label")) // unique per call and answer, so a button can never act on another call
            .putExtra("callId", callId).putExtra("label", label)
        val pi = PendingIntent.getBroadcast(ctx, req, i, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        return Notification.Action.Builder(Icon.createWithResource(ctx, R.drawable.ic_bg_service_small), text, pi).build()
    }

    /** The current call's alert: the engine's finding and the trusted contact's word, kept apart. */
    private val current = CallAlert()

    /** An engine alert. */
    @Synchronized
    fun show(ctx: Context, callId: String, level: String, reason: String) {
        current.fromEngine(callId, level, reason)
        post(ctx, callId)
    }

    /** The trusted contact spoke about the call in progress -> "shown" | "withdrawn" | "nothing". */
    @Synchronized
    fun trusted(ctx: Context, callId: String, said: String): String {
        if (!current.fromContact(callId, said)) return "nothing"
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.cancel(ALERT_ID) // posted afresh, so it pops up again instead of changing silently
        if (said != "safe") { post(ctx, callId); return "shown" }
        val line = Lang.t(ctx, "tc_safe")
        val n = Notification.Builder(ctx, ALERT)
            .setSmallIcon(R.drawable.ic_bg_service_small)
            .setContentTitle(Lang.t(ctx, "tc_ok_title"))
            .setContentText(line)
            .setStyle(Notification.BigTextStyle().bigText(line))
            .setCategory(Notification.CATEGORY_ALARM)
            .setAutoCancel(true)
            .setTimeoutAfter(ALERT_TTL_MS)
            .setContentIntent(openApp(ctx))
            .build()
        nm.notify(ALERT_ID, n)
        vibrate(ctx, longArrayOf(0, 150))
        return "withdrawn"
    }

    /** Heads-up notification plus a vibration pattern: the phone is at the user's ear, so haptics matter most. */
    private fun post(ctx: Context, callId: String) {
        val scam = current.level() == "scam"
        // When the trusted contact has spoken, that is the first line (visible without expanding) and the engine's own finding is named as PHAROS's.
        val said = if (current.contact == "scam" || current.contact == "warn") Lang.t(ctx, "tc_" + current.contact) else ""
        val found = if (current.engine == "safe") "" else current.engineReason
        val text = if (said.isEmpty()) found else if (found.isEmpty()) said else "$said\nPHAROS: $found"
        val n = Notification.Builder(ctx, ALERT)
            .setSmallIcon(R.drawable.ic_bg_service_small)
            .setContentTitle(Lang.t(ctx, if (scam) "a_scam" else "a_warn"))
            .setContentText(said.ifEmpty { found })
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setCategory(Notification.CATEGORY_ALARM)
            .setAutoCancel(true)
            .setTimeoutAfter(ALERT_TTL_MS)
            .setContentIntent(openApp(ctx))
            .addAction(action(ctx, callId, "scam", Lang.t(ctx, "b_real"), 11))
            .addAction(action(ctx, callId, "safe", Lang.t(ctx, "b_false"), 12))
            .build()
        ctx.getSystemService(NotificationManager::class.java).notify(ALERT_ID, n)
        vibrate(ctx, if (scam) longArrayOf(0, 500, 200, 500, 200, 500) else longArrayOf(0, 300, 150, 300))
    }

    /** After the call: what PHAROS found, with the two answer buttons. Replaces the alert of that call. */
    @Synchronized
    fun summary(ctx: Context, callId: String, level: String, reasonEn: String, durMs: Long) {
        val lang = Lang.of(ctx)
        val dur = Lang.duration(lang, durMs)
        val flagged = level != "safe"
        val found = if (flagged) Lang.t(lang, "s_flag_text", Lang.reason(lang, reasonEn), dur) else Lang.t(lang, "s_safe_text", dur)
        // The title and the rest of the text are the engine's own result; what the trusted contact said is added as a separate line.
        val text = if (current.callId == callId && current.contact.isNotEmpty()) Lang.t(lang, "tc_" + current.contact) + "\n" + found else found
        val b = Notification.Builder(ctx, SUMMARY)
            .setSmallIcon(R.drawable.ic_bg_service_small)
            .setContentTitle(Lang.t(lang, when (level) { "scam" -> "s_scam_title"; "warn" -> "s_warn_title"; else -> "s_safe_title" }))
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setAutoCancel(true)
            .setTimeoutAfter(SUMMARY_TTL_MS)
            .setContentIntent(openApp(ctx))
            .addAction(action(ctx, callId, "scam", Lang.t(lang, if (flagged) "b_real" else "b_was_scam"), 21))
            .addAction(action(ctx, callId, "safe", Lang.t(lang, if (flagged) "b_false" else "b_was_fine"), 22))
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.cancel(ALERT_ID)
        nm.notify(SUMMARY_ID, b.build())
    }

    /** The user answered from a notification button: swap whatever was shown for a short thank-you. */
    fun thanks(ctx: Context) {
        val n = Notification.Builder(ctx, SUMMARY)
            .setSmallIcon(R.drawable.ic_bg_service_small)
            .setContentTitle(Lang.t(ctx, "thanks"))
            .setAutoCancel(true)
            .setTimeoutAfter(THANKS_TTL_MS)
            .build()
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.cancel(ALERT_ID)
        nm.notify(SUMMARY_ID, n)
    }

    /** A new call is starting: nothing from an earlier call (alert, outage notice, summary) may still be on screen. */
    @Synchronized
    fun clearCall(ctx: Context) {
        current.start("")
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.cancel(ALERT_ID); nm.cancel(DOWN_ID); nm.cancel(SUMMARY_ID)
        Status.lastScamAt = 0L
    }

    /** The engine can't be reached, so this call is NOT being checked. Shown once per outage; not a scam alert. */
    fun engineDown(ctx: Context) {
        val n = Notification.Builder(ctx, ALERT)
            .setSmallIcon(R.drawable.ic_bg_service_small)
            .setContentTitle(Lang.t(ctx, "down_title"))
            .setContentText(Lang.t(ctx, "down_text"))
            .setCategory(Notification.CATEGORY_ERROR)
            .setAutoCancel(true)
            .setTimeoutAfter(DOWN_TTL_MS)
            .setContentIntent(openApp(ctx))
            .build()
        ctx.getSystemService(NotificationManager::class.java).notify(DOWN_ID, n)
        vibrate(ctx, longArrayOf(0, 200, 100, 200))
    }

    fun engineUp(ctx: Context) = ctx.getSystemService(NotificationManager::class.java).cancel(DOWN_ID)

    @Suppress("DEPRECATION")
    private fun vibrate(ctx: Context, pattern: LongArray) {
        val v: Vibrator = if (Build.VERSION.SDK_INT >= 31) {
            ctx.getSystemService(VibratorManager::class.java).defaultVibrator
        } else {
            ctx.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }
        // USAGE_ALARM so the system doesn't drop the haptics while a call is active.
        val attrs = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build()
        v.vibrate(VibrationEffect.createWaveform(pattern, -1), attrs)
    }
}

/** What the AI engine calls to tell the user something. level: "safe" | "warn" | "scam"; score 0.0-1.0. */
object Verdicts {
    fun report(ctx: Context, callId: String, level: String, score: Double, reason: String, tags: String = "") {
        Bridge.log("[VERDICT] $level (%.2f) $reason".format(score))
        Bridge.emit("verdict", "callId" to callId, "level" to level, "score" to score, "reason" to reason, "tags" to tags)
        if (level == "scam") { Status.lastScamAt = System.currentTimeMillis(); Status.lastScamTags = tags }
        if (level != "safe") Alerts.show(ctx.applicationContext, callId, level, reason)
    }
}
