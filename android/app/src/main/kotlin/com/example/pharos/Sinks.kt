package com.example.pharos

import android.content.Context
import java.io.File
import java.util.concurrent.CopyOnWriteArrayList

/**
 * THE HOOK FOR THE PHAROS AI ENGINE. Implement this and register it:
 *
 *     Sinks.extra.add(MyEngineSink())
 *
 * Contract: calls are made on a dedicated worker thread, strictly in order, never concurrently,
 * and never on the audio thread, so a slow model cannot drop audio (chunks queue up instead).
 * Per call: onCallStart, then onChunk for every window (16 kHz mono PCM16, [Settings.chunkSec]
 * seconds each), then onCallEnd. Report results with [Verdicts.report].
 */
fun interface ChunkSink {
    fun onChunk(chunk: AudioChunk)
    fun onCallStart(callId: String, kind: String) {}
    fun onCallEnd(callId: String) {}
}

object Sinks {
    val extra = CopyOnWriteArrayList<ChunkSink>()
}

/** Debug only (Settings > keep chunks): WAVs under Android/data/<pkg>/files/chunks, newest 100 kept. */
class DebugFileSink(ctx: Context) : ChunkSink {
    private val root = File(ctx.getExternalFilesDir(null), "chunks").apply { mkdirs() }

    override fun onChunk(chunk: AudioChunk) {
        val dir = File(root, chunk.callId).apply { mkdirs() }
        File(dir, "chunk_%03d_%s_%s.wav".format(chunk.index, chunk.channel, chunk.source)).writeBytes(chunk.toWav())
        root.walkTopDown().filter { it.isFile }.sortedBy { it.lastModified() }.toList().dropLast(100).forEach { it.delete() }
    }
}
