package com.example.pharos

import android.content.Context
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.Executors
import org.json.JSONObject

/**
 * Sends every chunk to the PHAROS engine server (pharos-engine/server.py) and turns its verdicts into alerts.
 * Off unless the user enables it in Settings (call audio leaves the phone). Has its own worker thread (one
 * instance per call), so a slow server delays only the engine's verdicts, never the audio or the other sinks.
 */
class EngineSink(private val ctx: Context, base: String, private val token: String) : ChunkSink {
    private val base = base.trimEnd('/')
    private val pool = Executors.newSingleThreadExecutor()
    private var shown = "safe"        // highest level already shown for this call
    private var firstMs = -1L         // wall-clock start of the call's first chunk, so the engine gets call-relative times
    private var lastEndMs = -1L       // wall-clock end of the last chunk: with firstMs, the length of the call for the summary
    private var answered = 0          // chunks the engine answered: a call it never answered gets no summary
    private var peakReason = ""       // the engine's own wording for the highest level (translated when it is shown)
    private var fails = 0             // consecutive failed requests; the user is told once when the engine can't be reached
    private val overlapMs = (Settings.load(ctx).overlapSec * 1000).toLong()   // chunks overlap by this much: the server removes the repeated words

    override fun onCallStart(callId: String, kind: String) {
        shown = "safe"; firstMs = -1L; lastEndMs = -1L; answered = 0; peakReason = ""; fails = 0
    }

    override fun onChunk(chunk: AudioChunk) {
        if (chunk.rmsDb < -100f) return  // digital silence (the modem gates VOICE_UPLINK while the user is quiet)
        if (firstMs < 0) firstMs = chunk.startMs
        lastEndMs = maxOf(lastEndMs, chunk.startMs + chunk.durationMs)
        val rel = chunk.startMs - firstMs
        pool.execute { send(chunk, rel) }
    }

    private fun send(chunk: AudioChunk, relMs: Long) {
        val body = ByteBuffer.allocate(chunk.pcm.size * 2).order(ByteOrder.LITTLE_ENDIAN)
            .also { b -> chunk.pcm.forEach { b.putShort(it) } }.array()
        val t0 = System.currentTimeMillis()
        val r = post("/v1/chunk?call=${enc(chunk.callId)}&index=${chunk.index}&channel=${chunk.channel}&start_ms=$relMs&overlap_ms=${if (chunk.index > 0) overlapMs else 0}", body)
        if (r == null) {
            Bridge.emit("engine", "callId" to chunk.callId, "ok" to false)
            if (++fails == 2) Alerts.engineDown(ctx.applicationContext)   // a scam call would otherwise pass unnoticed
            return
        }
        if (fails >= 2) Alerts.engineUp(ctx.applicationContext)
        fails = 0
        answered++
        val level = r.optString("level", "safe")
        val score = r.optDouble("score", 0.0)
        Bridge.emit(
            "engine", "callId" to chunk.callId, "ok" to true, "index" to chunk.index, "level" to level, "score" to score,
            "text" to r.optString("text"), "asrMs" to r.optInt("asr_ms"), "rttMs" to (System.currentTimeMillis() - t0),
        )
        if (rank(level) > rank(shown) && chunk.callId == Status.callId) {
            shown = level
            val evidence = r.optJSONArray("evidence")?.let { a -> List(a.length()) { a.getString(it) } }.orEmpty()
            val why = Lang.shownEvidence(evidence).joinToString("; ")
            peakReason = r.optString("reason").ifBlank { "Pattern matches known scam calls" } + if (why.isNotBlank()) " ($why)" else ""
            Verdicts.report(ctx, chunk.callId, level, score, Lang.reason(Lang.of(ctx), peakReason), Lang.tags(peakReason))
        }
    }

    override fun onCallEnd(callId: String) {
        pool.execute {
            post("/v1/end?call=${enc(callId)}", ByteArray(0))
            // Queued chunks have all been analysed by now, so `shown` is the call's final level.
            if (answered > 0 && firstMs >= 0 && callId == Status.callId && Status.call == "none") Alerts.summary(ctx.applicationContext, callId, shown, peakReason, lastEndMs - firstMs)
        }
        pool.shutdown() // queued chunks still get analysed
    }

    private fun rank(l: String) = when (l) { "scam" -> 2; "warn" -> 1; else -> 0 }
    private fun post(path: String, body: ByteArray) = post(base, token, path, body)

    companion object {
        private fun enc(s: String) = URLEncoder.encode(s, "UTF-8")

        private fun post(base: String, token: String, path: String, body: ByteArray): JSONObject? = try {
            val c = URL(base + path).openConnection() as HttpURLConnection
            c.requestMethod = "POST"; c.doOutput = true
            c.connectTimeout = 4000; c.readTimeout = 30000
            c.setRequestProperty("X-Pharos-Token", token)
            c.setRequestProperty("Content-Type", "application/octet-stream")
            c.setFixedLengthStreamingMode(body.size)
            c.outputStream.use { it.write(body) }
            if (c.responseCode == 200) JSONObject(c.inputStream.bufferedReader().use { it.readText() })
            else { Bridge.log("[ENGINE] HTTP ${c.responseCode} for $path"); null }
        } catch (e: Exception) {
            Bridge.log("[ENGINE] ${e.javaClass.simpleName}: ${e.message}")
            null
        }

        /** Settings > "Save & test connection": reachable? token accepted? what the server runs. (ok, sentence in [lang]). Blocking: call off the main thread. */
        fun test(url: String, token: String, lang: String): Pair<Boolean, String> = try {
            val c = URL(url.trimEnd('/') + "/v1/health").openConnection() as HttpURLConnection
            c.connectTimeout = 5000; c.readTimeout = 8000
            c.setRequestProperty("X-Pharos-Token", token)
            if (c.responseCode != 200) false to Lang.t(lang, "eng_http", c.responseCode)
            else {
                val j = JSONObject(c.inputStream.bufferedReader().use { it.readText() })
                if (!j.optBoolean("auth")) false to Lang.t(lang, "eng_token")
                else true to Lang.t(lang, "eng_ready", j.optString("asr"), j.optString("device")) +
                    (if (j.optBoolean("indic")) " + " + Lang.t(lang, "x_indic") else "") + (if (j.optBoolean("voice")) " + " + Lang.t(lang, "x_voice") else "") +
                    (if (j.optBoolean("adapt")) " + " + Lang.t(lang, "x_learn") else "")
            }
        } catch (e: Exception) { false to Lang.t(lang, "eng_unreach", cause(lang, e)) }

        /** A reason a person can act on, not a Java exception message. */
        private fun cause(lang: String, e: Exception) = when (e) {
            is java.net.UnknownHostException -> Lang.t(lang, "c_host")
            is java.net.SocketTimeoutException -> Lang.t(lang, "c_timeout")
            is java.net.ConnectException -> Lang.t(lang, "c_refused")
            else -> e.javaClass.simpleName
        }

        /** The user's verdict on a call ("scam" | "safe"); the engine uses it to adapt its alert thresholds. No-op unless the engine is on. */
        fun feedback(ctx: Context, callId: String, label: String) {
            val s = Settings.load(ctx)
            if (!s.engineOn || s.engineUrl.isBlank() || label !in setOf("scam", "safe")) return
            Thread {
                val r = post(s.engineUrl.trimEnd('/'), s.engineToken, "/v1/feedback?call=${enc(callId)}&label=$label", ByteArray(0))
                Bridge.log("[ENGINE] feedback '$label' for $callId: " + (if (r?.optBoolean("ok") == true) "counted" else "not recorded"))
            }.start()
        }
    }
}
