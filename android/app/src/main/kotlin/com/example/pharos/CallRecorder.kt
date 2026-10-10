package com.example.pharos

import android.media.AudioRecord
import android.os.Process
import java.util.concurrent.CopyOnWriteArrayList

/**
 * Captures one call as one or two time-aligned tracks and hands every chunk to [deliver]
 * (which must return fast; the service queues it onto the sink thread).
 *
 *  - cellular + [Settings.splitCall]: a "remote" track (VOICE_DOWNLINK, the other party) and a "local"
 *    track (VOICE_UPLINK, this phone's user). Both tracks cut the same window length from the same start
 *    time, so chunk N of each covers the same moment of the call.
 *  - anything else: one "mixed" track from the configured source.
 *
 * A track moves along its own fallback chain when a source can't open, or (remote/mixed tracks only)
 * returns exact zeros for [SILENT_MS] because the framework muted it instead of failing it. The local
 * track never rotates: the modem gates VOICE_UPLINK to exact zeros whenever the user is silent.
 * ponytail: a track never promotes back to its preferred source; pick the right one in Capture Lab instead.
 */
class CallRecorder(
    private val callId: String,
    private val cfg: Settings,
    kind: String,
    private val deliver: (AudioChunk) -> Unit,
) {
    private companion object { const val SILENT_MS = 8000 }

    private class Plan(val order: List<String>, val rotateOnSilence: Boolean)

    private val plans: List<Plan> = if (kind == "cellular" && cfg.splitCall) {
        listOf(
            Plan(listOf("VOICE_DOWNLINK", "VOICE_CALL", "MIC"), rotateOnSilence = true),
            Plan(listOf("VOICE_UPLINK"), rotateOnSilence = false),
        )
    } else {
        val preferred = when (kind) { "voip" -> cfg.sourceVoip; "manual" -> "MIC"; else -> cfg.sourceCall }
        listOf(Plan((listOf(preferred) + Sources.FALLBACK).distinct(), rotateOnSilence = true))
    }
    private val tracks = CopyOnWriteArrayList<Track>()

    fun start() {
        val t0 = System.currentTimeMillis()
        plans.forEachIndexed { i, p -> tracks += Track(p, t0, reportsLevel = i == 0).also { it.start() } }
    }

    fun finish() { tracks.forEach { it.running = false } }

    fun join(ms: Long) { tracks.forEach { it.join(ms) } }

    private fun publishSource() {
        Status.source = tracks.map { it.src }.filter { it.isNotEmpty() }.joinToString("+")
        Bridge.emit("state", "source" to Status.source)
    }

    private inner class Track(
        private val plan: Plan,
        private val t0: Long,
        private val reportsLevel: Boolean,
    ) : Thread("pharos-capture-${plan.order[0]}") {
        @Volatile var running = true
        @Volatile var src = ""
        private var idx = -1
        private var rec: AudioRecord? = null
        private var index = 0

        /** Opens the next usable source after [idx]. True if it switched; the old record is released. */
        private fun openNext(): Boolean {
            var i = idx + 1
            while (i < plan.order.size) {
                val name = plan.order[i]
                val (r, err) = Capture.open(Sources.all.getValue(name))
                if (r != null) {
                    rec?.run { stop(); release() }
                    rec = r; idx = i; src = name
                    Bridge.log("[CAP] ${Sources.channel(name)} track using $name")
                    publishSource()
                    return true
                }
                Bridge.log("[CAP] $name unavailable: $err")
                i++
            }
            return false
        }

        override fun run() {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_AUDIO)
            if (!openNext()) {
                Bridge.log("[ERR] no audio source could be opened for ${plan.order[0]}")
                return
            }
            val sr = Capture.SR
            val asm = ChunkAssembler(sr, cfg.chunkSec, cfg.overlapSec) { pcm, start, final ->
                deliver(AudioChunk(callId, index++, t0 + start * 1000L / sr, sr, src, pcm, final))
            }
            val frame = ShortArray(sr / 50)
            var zeros = 0
            var lvlSum = 0.0
            var lvlN = 0
            var warned = false
            while (running) {
                val n = rec!!.read(frame, 0, frame.size)
                if (n <= 0) {
                    Bridge.log("[ERR] read returned $n on $src")
                    if (!openNext()) break
                    continue
                }
                asm.feed(frame, n)

                if (plan.rotateOnSilence) {
                    zeros = if (Pcm.peak(frame, n) == 0) zeros + n else 0
                    if (zeros >= sr / 1000 * SILENT_MS) {
                        zeros = 0
                        Bridge.log("[CAP] $src is returning digital silence")
                        if (!openNext() && !warned) { warned = true; Bridge.log("[WARN] no fallback source left; still on $src") }
                    }
                }

                if (reportsLevel) {
                    lvlSum += Pcm.sumSq(frame, n); lvlN += n
                    if (lvlN >= sr / 5) {
                        Status.levelDb = Pcm.db(lvlSum, lvlN)
                        Bridge.emit("level", "db" to Status.levelDb.toDouble())
                        lvlSum = 0.0; lvlN = 0
                    }
                }
            }
            asm.flush(sr) // keep the tail only if it holds >= 1 s of new audio
            rec?.run { stop(); release() }
            rec = null
        }
    }
}
