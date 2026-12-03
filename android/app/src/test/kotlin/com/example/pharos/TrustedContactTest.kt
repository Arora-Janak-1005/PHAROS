package com.example.pharos

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class TrustedContactTest {
    @Test fun onlyTheThreeVerdictsAreRead() {
        for (v in listOf("scam", "warn", "safe")) assertEquals(v, TrustedContact.parse("PHAROS-TC1 $v"))
        for (bad in listOf("", "scam", "PHAROS-TC1", "PHAROS-TC1 block", "PHAROS-TC2 scam", "PHAROS-TC1 scam now")) assertNull(bad, TrustedContact.parse(bad))
    }

    @Test fun okWithNothingRaisedDoesNothing() {
        val a = CallAlert()
        assertFalse(a.fromContact("c1", "safe"))
        assertEquals("", a.contact)
        assertEquals("safe", a.level())
    }

    @Test fun aWarningFromTheContactNeverBecomesTheEnginesFinding() {
        val a = CallAlert()
        assertTrue(a.fromContact("c1", "scam"))
        assertEquals("scam", a.level())
        assertEquals("safe", a.engine)
        assertEquals("", a.engineReason)
    }

    @Test fun okWithdrawsAnAlertFromEitherSideAndOnlyOnceForItsOwn() {
        val a = CallAlert()
        a.fromContact("c1", "warn")
        assertTrue(a.fromContact("c1", "safe"))
        assertEquals("safe", a.level())
        assertFalse(a.fromContact("c1", "safe"))
        a.fromEngine("c2", "scam", "asks for OTP/PIN/card details")
        assertTrue(a.fromContact("c2", "safe"))
        assertEquals("safe", a.level())
        assertEquals("scam", a.engine) // the engine's record stays
    }

    @Test fun theStrongerOfTheTwoIsShownAndANewEngineAlertReplacesAnEarlierOk() {
        val a = CallAlert()
        a.fromContact("c1", "scam")
        a.fromEngine("c1", "warn", "pressures you to act now")
        assertEquals("scam", a.level())
        a.fromContact("c1", "safe")
        a.fromEngine("c1", "scam", "asks for OTP/PIN/card details")
        assertEquals("", a.contact)
        assertEquals("scam", a.level())
    }

    @Test fun nothingCarriesOverToTheNextCall() {
        val a = CallAlert()
        a.fromContact("c1", "scam")
        assertFalse(a.fromContact("c2", "safe"))
        assertEquals("safe", a.level())
    }
}
