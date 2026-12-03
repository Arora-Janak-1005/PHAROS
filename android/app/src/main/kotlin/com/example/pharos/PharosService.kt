package com.example.pharos

import android.app.Notification
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioManager
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.PowerManager
import android.os.SystemClock
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.concurrent.Executor
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit

/**
 * Always-on foreground service. Start it once while the app is visible (Android 14 only lets a
 * microphone service start then); it keeps running and opens/closes capture as calls come and go.
 *
 * "Call active" = AudioManager mode is IN_CALL (cellular) or IN_COMMUNICATION (any VoIP app: WhatsApp,
 * Meet, Telegram...). Unlike notification text matching, this is language-independent and only true
 * once the call is actually connected.
 */
class PharosService : Service() {
    companion object {
        const val NOTIF_ID = 888
        const val FORCE_START = "pharos.FORCE_START"
        const val FORCE_STOP = "pharos.FORCE_STOP"
        const val PROBE = "pharos.PROBE"
        const val CONFIG = "pharos.CONFIG"
        const val REFRESH = "pharos.REFRESH"

        fun start(ctx: Context, action: String? = null) {
            ctx.startForegroundService(Intent(ctx, PharosService::class.java).setAction(action))
        }

        /** The notification text and channel names follow the settings (engine on/off, language): call after they change. */
        fun refresh(ctx: Context) { if (Status.service) start(ctx, REFRESH) }

        fun stop(ctx: Context) {
            ctx.stopService(Intent(ctx, PharosService::class.java))
        }
    }

    private lateinit var audio: AudioManager
    private lateinit var thread: HandlerThread
    private lateinit var h: Handler
    private val sinkPool = ThreadPoolExecutor(1, 1, 0L, TimeUnit.MILLISECONDS, LinkedBlockingQueue<Runnable>()) { r ->
        Thread(r, "pharos-sinks")
    }
    private var wake: PowerManager.WakeLock? = null
    private var trusted: TrustedContactListener? = null

    // Only touched on the `h` thread.
    private var recorder: CallRecorder? = null
    private var callId = ""
    private var callSinks: List<ChunkSink> = emptyList()
    private var forced = false
    private var lastCallSeen = 0L

    private val modeListener = AudioManager.OnModeChangedListener { h.post { poll() } }
    private val tick = object : Runnable {
        override fun run() { poll(); h.postDelayed(this, 500) }
    }
    private val bridgeSink = ChunkSink { c ->
        Status.chunks++
        Bridge.emit(
            "chunk", "callId" to c.callId, "index" to c.index, "durMs" to c.durationMs,
            "rmsDb" to c.rmsDb.toDouble(), "source" to c.source, "channel" to c.channel, "final" to c.isFinal,
        )
    }

    override fun onCreate() {
        super.onCreate()
        Alerts.ensureChannels(this)
        try {
            startForeground(NOTIF_ID, notification(statusText(false)), ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE)
        } catch (e: Exception) { // RECORD_AUDIO revoked, or the system refused a background start
            Bridge.log("[ERR] cannot run as foreground service: ${e.message}")
            stopSelf()
            return
        }
        audio = getSystemService(AudioManager::class.java)
        thread = HandlerThread("pharos-watch").also { it.start() }
        h = Handler(thread.looper)
        wake = getSystemService(PowerManager::class.java).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "pharos:capture")
        audio.addOnModeChangedListener(Executor { h.post(it) }, modeListener)
        h.post(tick)
        trusted = TrustedContactListener(applicationContext).also { it.start() } // idle until a trusted contact is set
        Status.service = true
        Bridge.log("[SVC] monitoring started")
        publish()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!::h.isInitialized) return START_NOT_STICKY
        when (intent?.action) {
            FORCE_START -> h.post { forced = true; if (recorder == null) begin("manual") }
            FORCE_STOP -> h.post { forced = false; end() }
            // Test hooks, reachable only by root/adb (the service is not exported):
            //   am start-foreground-service -n <pkg>/.PharosService -a pharos.PROBE --ei seconds 24
            //   am start-foreground-service -n <pkg>/.PharosService -a pharos.CONFIG --ez keepChunks true
            // PROBE pauses auto-capture, records every call source at once, then lets auto-capture resume.
            PROBE -> h.post {
                forced = true
                end() // free the call source first (an outgoing call is captured from dial, before this fires)
                h.postDelayed({
                    Probe.run(this, intent?.getIntExtra("seconds", 24) ?: 24, concurrent = true, only = Probe.CALL_SOURCES) {
                        h.post { forced = false }
                    }
                }, 700)
            }
            REFRESH -> h.post { Alerts.ensureChannels(this); notify(statusText(recorder != null)) }
            CONFIG -> {
                Settings.save(this, intent?.extras?.let { x -> x.keySet().associateWith { k -> x.get(k) } } ?: emptyMap<String, Any?>())
                // not part of Settings on purpose: the app's screens never see or change it
                intent?.getStringExtra("trustedContact")?.let { TrustedContact.setAddress(this, it) }
            }
        }
        return START_STICKY
    }

    private fun poll() {
        if (forced) return
        val kind = when (audio.mode) {
            AudioManager.MODE_IN_CALL -> "cellular"
            AudioManager.MODE_IN_COMMUNICATION -> "voip"
            else -> null
        }
        val now = SystemClock.elapsedRealtime()
        if (kind != null) {
            lastCallSeen = now
            if (recorder == null) begin(kind)
        } else if (recorder != null && now - lastCallSeen > 1500) { // debounce brief mode flaps (hold/swap)
            end()
        }
    }

    private fun begin(kind: String) {
        val cfg = Settings.load(this)
        val id = SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(System.currentTimeMillis())
        val sinks = listOf(bridgeSink) + (if (cfg.keepChunks) listOf(DebugFileSink(this)) else emptyList()) +
            (if (cfg.engineOn && cfg.engineUrl.isNotBlank()) listOf(EngineSink(this, cfg.engineUrl, cfg.engineToken)) else emptyList()) +
            Sinks.extra
        callId = id
        callSinks = sinks
        Status.call = kind; Status.chunks = 0; Status.recording = true; Status.callId = id
        Bridge.log("[CALL] $kind call started ($id)")
        wake?.acquire(4 * 60 * 60 * 1000L)
        Alerts.clearCall(this) // nothing from an earlier call may still be on screen
        notify(statusText(true))

        sinkPool.execute { sinks.forEach { s -> guard { s.onCallStart(id, kind) } } }
        recorder = CallRecorder(id, cfg, kind) { c ->
            if (sinkPool.queue.size > 20) Bridge.log("[WARN] sinks are falling behind (${sinkPool.queue.size} chunks queued)")
            sinkPool.execute { sinks.forEach { s -> guard { s.onChunk(c) } } }
        }.also { it.start() }
        publish()
    }

    private fun end() {
        val r = recorder ?: return
        recorder = null
        val sinks = callSinks
        val id = callId
        r.finish()
        Thread {
            r.join(3000) // let it flush the final chunk before announcing the end
            sinkPool.execute { sinks.forEach { s -> guard { s.onCallEnd(id) } } }
        }.start()
        if (wake?.isHeld == true) wake?.release()
        Status.call = "none"; Status.recording = false; Status.source = ""
        Bridge.log("[CALL] ended ($id)")
        notify(statusText(false))
        publish()
    }

    private inline fun guard(block: () -> Unit) {
        try { block() } catch (e: Exception) { Bridge.log("[ERR] sink failed: ${e.message}") }
    }

    private fun publish() = Bridge.emit(
        "state", "service" to Status.service, "call" to Status.call,
        "recording" to Status.recording, "source" to Status.source, "chunks" to Status.chunks,
    )

    /** The truth about what this notification promises: calls are only checked when the engine is on and has an address and token. */
    private fun statusText(inCall: Boolean): String {
        val s = Settings.load(this)
        val ready = s.engineOn && s.engineUrl.isNotBlank() && s.engineToken.isNotBlank()
        return Lang.t(this, if (inCall) (if (ready) "call_on" else "call_off") else when { !s.engineOn -> "idle_off"; !ready -> "idle_unset"; else -> "idle_on" })
    }

    private fun notification(text: String): Notification = Notification.Builder(this, Alerts.STATUS)
        .setSmallIcon(R.drawable.ic_bg_service_small)
        .setContentTitle("PHAROS")
        .setContentText(text)
        .setOngoing(true)
        .setContentIntent(Alerts.openApp(this))
        .build()

    private fun notify(text: String) {
        getSystemService(NotificationManager::class.java).notify(NOTIF_ID, notification(text))
    }

    override fun onDestroy() {
        trusted?.stop()
        if (::h.isInitialized) {
            h.removeCallbacksAndMessages(null)
            audio.removeOnModeChangedListener(modeListener)
            recorder?.finish()
            recorder = null
            thread.quitSafely()
        }
        if (wake?.isHeld == true) wake?.release()
        sinkPool.shutdown() // queued chunk deliveries still finish
        Status.service = false; Status.call = "none"; Status.recording = false
        Bridge.log("[SVC] stopped")
        publish()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
