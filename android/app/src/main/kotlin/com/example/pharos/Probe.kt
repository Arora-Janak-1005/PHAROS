package com.example.pharos

import android.content.Context
import android.media.AudioManager
import java.io.File

/**
 * Capture Lab: records a few seconds from AudioSources and reports what each one really returned,
 * including a loudness timeline (dBFS per 500 ms) so you can see WHO each source heard.
 * Which sources work is decided by the phone's audio HAL and by whether this APK is installed as a
 * privileged app, so it can only be measured. WAVs land in Android/data/<pkg>/files/probe.
 */
object Probe {
    @Volatile private var running = false
    private const val BIN = Capture.SR / 2

    /** The sources that matter during a cellular call. */
    val CALL_SOURCES = listOf("VOICE_CALL", "VOICE_DOWNLINK", "VOICE_UPLINK", "REMOTE_SUBMIX", "VOICE_COMMUNICATION", "MIC")

    /**
     * concurrent=false: one source after another (the Capture Lab button).
     * concurrent=true: all at once, so a single scripted call covers every source.
     */
    fun run(
        ctx: Context,
        secondsEach: Int = 3,
        concurrent: Boolean = false,
        only: List<String> = Sources.all.keys.toList(),
        onDone: () -> Unit = {},
    ) {
        if (running) return
        if (Status.recording) {
            Bridge.log("[PROBE] a call is being captured; try again after it ends")
            Bridge.emit("probe_done")
            onDone()
            return
        }
        running = true
        Thread({
            val am = ctx.getSystemService(AudioManager::class.java)
            val dir = File(ctx.getExternalFilesDir(null), "probe").apply { mkdirs() }
            Bridge.log("[PROBE] start: audio mode ${am.mode}, ${if (concurrent) "all at once" else "one by one"}, ${secondsEach}s")
            val jobs = only.map { name ->
                Thread({
                    val res = capture(name, secondsEach, dir, am.mode)
                    val tl = (res["timeline"] as? List<*>)?.joinToString(",") { "%.0f".format(it as Double) }
                    Bridge.log("[PROBE] $name ok=${res["ok"]} peak=${res["peak"]} rms=${(res["rmsDb"] as? Double)?.let { "%.1f".format(it) }} ${res["error"] ?: ""} tl=[$tl]")
                    Bridge.emit("probe", "result" to res)
                }, "pharos-probe-$name")
            }
            if (concurrent) {
                jobs.forEach { it.start() }
                jobs.forEach { it.join() }
            } else {
                jobs.forEach { it.start(); it.join() }
            }
            Bridge.emit("probe_done")
            running = false
            onDone()
        }, "pharos-probe").start()
    }

    private fun capture(name: String, seconds: Int, dir: File, mode: Int): Map<String, Any?> {
        val (rec, err) = Capture.open(Sources.all.getValue(name))
        if (rec == null) return mapOf("name" to name, "ok" to false, "error" to err)
        val total = Capture.SR * seconds
        val pcm = ShortArray(total)
        var got = 0
        while (got < total) {
            val n = rec.read(pcm, got, minOf(1600, total - got))
            if (n <= 0) break
            got += n
        }
        rec.stop(); rec.release()
        if (got > 0) File(dir, "$name.wav").writeBytes(Pcm.wav(pcm.copyOf(got), Capture.SR))
        val timeline = (0 until got step BIN).map { i ->
            val n = minOf(BIN, got - i)
            Pcm.rmsDb(pcm.copyOfRange(i, i + n), n).toDouble()
        }
        return mapOf(
            "name" to name, "ok" to (got > 0), "peak" to Pcm.peak(pcm, got),
            "rmsDb" to Pcm.rmsDb(pcm, got).toDouble(), "mode" to mode, "timeline" to timeline,
            "error" to if (got > 0) null else "read returned no data",
        )
    }
}
