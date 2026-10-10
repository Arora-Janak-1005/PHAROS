package com.example.pharos

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ChunkAssemblerTest {
    private class Got(val pcm: ShortArray, val start: Long, val final: Boolean)

    /** sampleRate=10 so a "second" is 10 samples; samples are their own stream index. */
    private fun run(chunkSec: Int, overlapSec: Int, total: Int, piece: Int, flushMin: Int): List<Got> {
        val out = mutableListOf<Got>()
        val a = ChunkAssembler(10, chunkSec, overlapSec) { p, s, f -> out += Got(p, s, f) }
        var i = 0
        while (i < total) {
            val n = minOf(piece, total - i)
            a.feed(ShortArray(n) { (i + it).toShort() }, n)
            i += n
        }
        a.flush(flushMin)
        return out
    }

    @Test fun fixedWindowsAndTail() {
        val g = run(chunkSec = 2, overlapSec = 0, total = 45, piece = 7, flushMin = 5)
        assertEquals(listOf(0L, 20L, 40L), g.map { it.start })
        assertEquals(listOf(20, 20, 5), g.map { it.pcm.size })
        assertEquals(listOf(false, false, true), g.map { it.final })
        assertEquals(20.toShort(), g[1].pcm[0]) // contiguous, nothing dropped or duplicated
    }

    @Test fun shortTailIsDropped() {
        val g = run(chunkSec = 2, overlapSec = 0, total = 43, piece = 10, flushMin = 5)
        assertEquals(2, g.size)
    }

    @Test fun overlapRepeatsTheEndOfThePreviousChunk() {
        val g = run(chunkSec = 2, overlapSec = 1, total = 40, piece = 6, flushMin = 5)
        assertEquals(listOf(0L, 10L, 20L), g.take(3).map { it.start })
        assertEquals(g[0].pcm.takeLast(10), g[1].pcm.take(10))
        assertTrue(g.none { it.pcm.size > 20 })
    }

    @Test fun wavHeaderIsValid() {
        val w = Pcm.wav(ShortArray(8) { 1 }, 16000)
        assertEquals(44 + 16, w.size)
        assertEquals("RIFF", String(w, 0, 4))
        assertEquals("WAVE", String(w, 8, 4))
        assertEquals(16000, (w[24].toInt() and 0xff) or ((w[25].toInt() and 0xff) shl 8))
    }
}
