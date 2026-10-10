package com.example.pharos

import android.content.Context
import android.media.AudioFormat
import android.media.AudioRecord
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.abs
import kotlin.math.log10

/**
 * AudioSource ids by name. Numeric on purpose: the call-audio sources (VOICE_CALL, VOICE_UPLINK,
 * VOICE_DOWNLINK, REMOTE_SUBMIX) need the privileged CAPTURE_AUDIO_OUTPUT permission and fail to
 * open on a normal install; that is exactly what Capture Lab probes for.
 */
object Sources {
    val all = linkedMapOf(
        "VOICE_CALL" to 4, "VOICE_DOWNLINK" to 3, "VOICE_UPLINK" to 2, "REMOTE_SUBMIX" to 8,
        "VOICE_COMMUNICATION" to 7, "MIC" to 1, "VOICE_RECOGNITION" to 6, "UNPROCESSED" to 9, "CAMCORDER" to 5,
    )
    const val DEFAULT_CALL = "VOICE_CALL"
    const val DEFAULT_VOIP = "REMOTE_SUBMIX"
    /** Tried in order when the configured source can't open or returns digital silence. */
    val FALLBACK = listOf("MIC", "VOICE_COMMUNICATION")

    /** Which party a source carries: the other person, this phone's user, or an unseparated mix. */
    fun channel(source: String) = when (source) {
        "VOICE_DOWNLINK" -> "remote"
        "VOICE_UPLINK" -> "local"
        else -> "mixed"
    }
}

data class Settings(
    val chunkSec: Int = 3,      // measured on the hosted engine: 3 s chunks with 1 s overlap reach SCAM about 4 s sooner than 5 s chunks
    val overlapSec: Int = 1,
    val sourceCall: String = Sources.DEFAULT_CALL,
    val sourceVoip: String = Sources.DEFAULT_VOIP,
    val keepChunks: Boolean = false,
    /** Cellular calls: deliver the other party (VOICE_DOWNLINK) and the user (VOICE_UPLINK) as separate chunks. */
    val splitCall: Boolean = true,
    /** Off by default. When on, every chunk is POSTed to the engine server at [engineUrl] (see EngineSink). */
    val engineOn: Boolean = false,
    val engineUrl: String = "",
    val engineToken: String = "",
    /** App, notification and alert language: en | hi | pa. */
    val lang: String = Lang.default(),
) {
    /** The token is never handed back to the UI, only whether one is set. */
    fun toMap() = mapOf(
        "chunkSec" to chunkSec, "overlapSec" to overlapSec,
        "sourceCall" to sourceCall, "sourceVoip" to sourceVoip, "keepChunks" to keepChunks,
        "splitCall" to splitCall, "engineOn" to engineOn, "engineUrl" to engineUrl,
        "engineTokenSet" to engineToken.isNotEmpty(), "lang" to lang,
    )

    companion object {
        private fun sp(c: Context) = c.getSharedPreferences("pharos", Context.MODE_PRIVATE)

        fun load(c: Context): Settings {
            val p = sp(c)
            val d = Settings()
            return Settings(
                p.getInt("chunkSec", d.chunkSec),
                p.getInt("overlapSec", d.overlapSec),
                p.getString("sourceCall", d.sourceCall) ?: d.sourceCall,
                p.getString("sourceVoip", d.sourceVoip) ?: d.sourceVoip,
                p.getBoolean("keepChunks", d.keepChunks),
                p.getBoolean("splitCall", d.splitCall),
                p.getBoolean("engineOn", d.engineOn),
                p.getString("engineUrl", d.engineUrl) ?: d.engineUrl,
                p.getString("engineToken", d.engineToken) ?: d.engineToken,
                p.getString("lang", d.lang)?.takeIf { it in Lang.supported } ?: d.lang,
            )
        }

        /** Applies only the known keys, clamped, so a bad value from the UI can't break capture. */
        fun save(c: Context, m: Map<*, *>) {
            val e = sp(c).edit()
            val chunk = (m["chunkSec"] as? Number)?.toInt()?.coerceIn(2, 30)
            if (chunk != null) e.putInt("chunkSec", chunk)
            (m["overlapSec"] as? Number)?.toInt()?.let {
                e.putInt("overlapSec", it.coerceIn(0, (chunk ?: load(c).chunkSec) - 1))
            }
            for (k in listOf("sourceCall", "sourceVoip")) {
                (m[k] as? String)?.takeIf { it in Sources.all }?.let { e.putString(k, it) }
            }
            (m["keepChunks"] as? Boolean)?.let { e.putBoolean("keepChunks", it) }
            (m["splitCall"] as? Boolean)?.let { e.putBoolean("splitCall", it) }
            (m["engineOn"] as? Boolean)?.let { e.putBoolean("engineOn", it) }
            (m["engineUrl"] as? String)?.trim()?.takeIf { it.isEmpty() || Regex("^https?://\\S{1,200}$").matches(it) }
                ?.let { e.putString("engineUrl", it) }
            (m["engineToken"] as? String)?.trim()?.takeIf { it.isNotEmpty() && it.length <= 100 }?.let { e.putString("engineToken", it) }
            (m["lang"] as? String)?.takeIf { it in Lang.supported }?.let { e.putString("lang", it) }
            e.apply()
        }
    }
}

/** One window of call audio: 16 kHz mono PCM16. This is what the AI engine receives. */
class AudioChunk(
    val callId: String,
    val index: Int,
    /** Wall-clock time (epoch ms) of the first sample. */
    val startMs: Long,
    val sampleRate: Int,
    /** Which AudioSource actually produced this audio (may differ from the configured one after a fallback). */
    val source: String,
    val pcm: ShortArray,
    /** True for the short tail flushed when the call ends. */
    val isFinal: Boolean,
) {
    /** "remote" = the other party, "local" = this phone's user, "mixed" = both together (or the mic fallback). */
    val channel: String get() = Sources.channel(source)
    val durationMs: Long get() = pcm.size * 1000L / sampleRate
    val rmsDb: Float get() = Pcm.rmsDb(pcm, pcm.size)
    fun toWav(): ByteArray = Pcm.wav(pcm, sampleRate)
}

object Pcm {
    fun sumSq(s: ShortArray, n: Int): Double {
        var sum = 0.0
        for (i in 0 until n) { val v = s[i].toDouble(); sum += v * v }
        return sum
    }

    /** dBFS of a sum of squares over n samples; -120 means digital silence. */
    fun db(sumSq: Double, n: Int): Float {
        if (n == 0) return -120f
        val ms = sumSq / n
        return if (ms < 1.0) -120f else (10 * log10(ms / (32768.0 * 32768.0))).toFloat()
    }

    fun rmsDb(s: ShortArray, n: Int): Float = db(sumSq(s, n), n)

    fun peak(s: ShortArray, n: Int): Int {
        var p = 0
        for (i in 0 until n) p = maxOf(p, abs(s[i].toInt()))
        return p
    }

    fun wav(pcm: ShortArray, sampleRate: Int): ByteArray {
        val dataLen = pcm.size * 2
        val b = ByteBuffer.allocate(44 + dataLen).order(ByteOrder.LITTLE_ENDIAN)
        b.put("RIFF".toByteArray()).putInt(36 + dataLen).put("WAVE".toByteArray())
        b.put("fmt ".toByteArray()).putInt(16).putShort(1).putShort(1)
            .putInt(sampleRate).putInt(sampleRate * 2).putShort(2).putShort(16)
        b.put("data".toByteArray()).putInt(dataLen)
        for (s in pcm) b.putShort(s)
        return b.array()
    }
}

/**
 * Cuts a PCM stream into fixed windows with optional overlap. Pure JVM (no Android types) so it is
 * unit-tested in ChunkAssemblerTest. [onChunk] gets (pcm, index of its first sample in the stream, isFinal).
 */
class ChunkAssembler(
    sampleRate: Int,
    chunkSec: Int,
    overlapSec: Int,
    private val onChunk: (ShortArray, Long, Boolean) -> Unit,
) {
    private val size = sampleRate * chunkSec
    private val keep = (sampleRate * overlapSec).coerceIn(0, size - 1)
    private val buf = ShortArray(size)
    private var fill = 0
    /** Samples in buf that no chunk has delivered yet (the overlap prefix is already delivered). */
    private var fresh = 0
    private var total = 0L

    fun feed(s: ShortArray, n: Int) {
        var i = 0
        while (i < n) {
            val take = minOf(size - fill, n - i)
            System.arraycopy(s, i, buf, fill, take)
            fill += take; fresh += take; i += take; total += take
            if (fill == size) {
                onChunk(buf.copyOf(), total - size, false)
                System.arraycopy(buf, size - keep, buf, 0, keep)
                fill = keep; fresh = 0
            }
        }
    }

    /** Emits the leftover tail as a final chunk if it holds at least [minFresh] new samples. */
    fun flush(minFresh: Int) {
        if (fresh >= minFresh) onChunk(buf.copyOf(fill), total - fill, true)
        fill = 0; fresh = 0
    }
}

object Capture {
    const val SR = 16000

    /** Opens and starts an AudioRecord; returns (record, null) or (null, reason). */
    fun open(source: Int): Pair<AudioRecord?, String?> = try {
        val min = AudioRecord.getMinBufferSize(SR, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
        val r = AudioRecord(source, SR, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, maxOf(min, SR / 5 * 2))
        if (r.state != AudioRecord.STATE_INITIALIZED) {
            r.release()
            null to "not initialised (no permission, or the source is unsupported)"
        } else {
            r.startRecording()
            if (r.recordingState != AudioRecord.RECORDSTATE_RECORDING) {
                r.release()
                null to "refused to start"
            } else r to null
        }
    } catch (e: Exception) {
        null to (e.message ?: e.javaClass.simpleName)
    }
}
