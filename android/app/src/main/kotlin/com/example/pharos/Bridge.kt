package com.example.pharos

import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.EventChannel

/** Live service state, readable from the UI at any time (events alone would be lost while the UI is closed). */
object Status {
    @Volatile var service = false
    /** none | cellular | voip | manual */
    @Volatile var call = "none"
    @Volatile var recording = false
    /** The newest call; a late answer from the engine about an older one is dropped instead of alerting during this one. */
    @Volatile var callId = ""
    /** When the last SCAM verdict was shown and what it was about (comma-separated tags): the home screen offers "what to do now" for 30 minutes. */
    @Volatile var lastScamAt = 0L
    @Volatile var lastScamTags = ""
    @Volatile var source = ""
    @Volatile var chunks = 0
    @Volatile var levelDb = -120f

    fun toMap(ctx: Context): Map<String, Any?> = mapOf(
        "service" to service, "call" to call, "recording" to recording, "source" to source,
        "chunks" to chunks, "levelDb" to levelDb.toDouble(),
        "scamTags" to (if (lastScamAt > 0 && System.currentTimeMillis() - lastScamAt < 30 * 60_000L) lastScamTags else null),
        "privileged" to (ctx.checkSelfPermission("android.permission.CAPTURE_AUDIO_OUTPUT") == PackageManager.PERMISSION_GRANTED),
        "audioMode" to ctx.getSystemService(AudioManager::class.java).mode,
        "device" to "${Build.MODEL} (Android ${Build.VERSION.RELEASE})",
        "version" to ctx.packageManager.getPackageInfo(ctx.packageName, 0).versionName,
        "config" to Settings.load(ctx).toMap(),
        "logs" to Bridge.recentLogs(),
    )
}

/** Service -> Flutter event stream. Events are dropped while no UI is attached; Status/logs cover that gap. */
object Bridge {
    private val main = Handler(Looper.getMainLooper())
    @Volatile private var sink: EventChannel.EventSink? = null
    private val ring = ArrayDeque<String>()

    fun attach(s: EventChannel.EventSink?) { sink = s }

    fun emit(type: String, vararg kv: Pair<String, Any?>) {
        val m = HashMap<String, Any?>()
        m["type"] = type
        m.putAll(kv)
        main.post { sink?.success(m) }
    }

    fun log(msg: String) {
        Log.i("PHAROS", msg)
        val line = "%tT %s".format(System.currentTimeMillis(), msg)
        synchronized(ring) { ring.addLast(line); if (ring.size > 200) ring.removeFirst() }
        emit("log", "msg" to line)
    }

    fun recentLogs(): List<String> = synchronized(ring) { ring.toList() }
}
