package com.example.pharos

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class LangTest {
    private fun specs(s: String) = Regex("%[sd]").findAll(s).map { it.value }.toList()

    @Test fun everyKeyIsTranslatedWithTheSameFormatSpecifiers() {
        for ((key, row) in Lang.TEXT) {
            assertEquals("$key needs English, Hindi and Punjabi", 3, row.size)
            for (i in 1..2) {
                assertTrue("$key[$i] is blank", row[i].isNotBlank())
                assertEquals("$key[$i] has other %s/%d than English", specs(row[0]), specs(row[i]))
            }
        }
    }

    @Test fun anEngineReasonIsTranslatedPieceByPiece() {
        val en = "claims to be an official/bank; asks for OTP/PIN/card details (based on: \"refund right away\"; the caller's voice got faster, louder than earlier in the call)"
        assertEquals(en, Lang.reason("en", en))
        for (lang in listOf("hi", "pa")) {
            val out = Lang.reason(lang, en)
            assertTrue(out, out.contains(Lang.t(lang, "r_authority") + "; " + Lang.t(lang, "r_otp")))
            assertTrue(out, out.contains(Lang.t(lang, "e_based") + ": \"refund right away\""))   // what was heard is quoted as it was heard
            assertTrue(out, out.contains(Lang.t(lang, "u_faster") + ", " + Lang.t(lang, "u_louder")))
            assertNotEquals(en, out)
        }
    }

    @Test fun whatTheCallerNamedReachesTheAlertAndIsTranslated() {
        val all = listOf("based on: \"x\"", "share otp", "pressure", "mentions: AnyDesk (app), HDFC bank (organisation)", "sounds like a known scam: \"y\" (0.80)")
        assertEquals(listOf("based on: \"x\"", "share otp", "mentions: AnyDesk (app), HDFC bank (organisation)"), Lang.shownEvidence(all))
        assertEquals(listOf("a", "b"), Lang.shownEvidence(listOf("a", "b", "c")))
        val out = Lang.reason("pa", "claims to be an official/bank (mentions: AnyDesk (app), HDFC bank (organisation))")
        assertTrue(out, out.contains(Lang.t("pa", "e_mentions") + ": AnyDesk (" + Lang.t("pa", "k_app") + "), HDFC bank (" + Lang.t("pa", "k_org") + ")"))
    }

    @Test fun aSentenceItDoesNotKnowStaysAsTheEngineWroteIt() {
        assertEquals("something new from a newer engine", Lang.reason("hi", "something new from a newer engine"))
    }

    @Test fun tagsTellTheAdviceScreenWhatTheCallWasAbout() {
        assertEquals("otp,authority", Lang.tags("asks for OTP/PIN/card details; claims to be an official/bank (based on: \"x\")"))
        assertEquals("money", Lang.tags("asks for money or fees"))
        assertEquals("", Lang.tags("Pattern matches known scam calls"))
        assertEquals("", Lang.tags("something new from a newer engine"))
    }

    @Test fun durations() {
        assertEquals("45 s", Lang.duration("en", 45_000))
        assertEquals("2 min 10 s", Lang.duration("en", 130_000))
        assertEquals("3 min", Lang.duration("en", 180_000))
        assertEquals("2 मिनट 10 सेकंड", Lang.duration("hi", 130_000))
    }

    @Test fun anUnknownLanguageFallsBackToEnglish() {
        assertEquals("Likely SCAM call", Lang.t("xx", "a_scam"))
    }
}
