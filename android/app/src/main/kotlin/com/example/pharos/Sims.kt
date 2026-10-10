package com.example.pharos

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.telephony.SubscriptionManager

/** The SIMs in the phone right now and the number each one reports. The sign-in screen offers exactly these numbers and nothing typed. */
object Sims {
    fun allowed(ctx: Context) = listOf(Manifest.permission.READ_PHONE_STATE, Manifest.permission.READ_PHONE_NUMBERS)
        .all { ctx.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }

    @SuppressLint("MissingPermission")
    @Suppress("DEPRECATION")
    fun list(ctx: Context): List<Map<String, Any>> {
        val sm = ctx.getSystemService(SubscriptionManager::class.java)
        return (sm.activeSubscriptionInfoList ?: emptyList()).sortedBy { it.simSlotIndex }.map {
            // Many SIMs (Indian ones especially) do not store their own number. From Android 13 getPhoneNumber() also falls back to the number
            // the carrier registers over IMS; before that only the number on the SIM is available.
            val number = if (Build.VERSION.SDK_INT >= 33) sm.getPhoneNumber(it.subscriptionId) else it.number
            mapOf("slot" to it.simSlotIndex + 1, "carrier" to (it.carrierName?.toString() ?: ""), "number" to (number ?: ""))
        }
    }
}
