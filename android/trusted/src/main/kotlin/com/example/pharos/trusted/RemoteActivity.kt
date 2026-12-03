package com.example.pharos.trusted

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothClass
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import java.util.Timer
import java.util.UUID
import kotlin.concurrent.schedule

/**
 * The trusted contact's phone: three buttons that warn the paired PHAROS phone during its call, over Bluetooth.
 * The wire format is in the PHAROS app's TrustedContact.kt; the two constants below must match it.
 */
class RemoteActivity : Activity() {
    private val service = UUID.fromString("7b0c6f52-2f1a-4d0e-9a3b-5b8f1c2d9e41")
    private val header = "PHAROS-TC1"
    private lateinit var status: TextView
    private val buttons = mutableListOf<Button>()

    override fun onCreate(saved: Bundle?) {
        super.onCreate(saved)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val pad = (20 * resources.displayMetrics.density).toInt()
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.rgb(16, 18, 24))
            setPadding(pad, pad * 2, pad, pad)
        }
        root.addView(label("PHAROS Trusted Contact", 22f, Color.WHITE))
        root.addView(label("Warn the person you look out for while they are on a call. Their phone shows that the warning came from you.", 14f, Color.LTGRAY))
        listOf(Triple("SCAM", "scam", Color.rgb(198, 40, 40)), Triple("SUSPICIOUS", "warn", Color.rgb(230, 145, 0)), Triple("NOT A SCAM", "safe", Color.rgb(46, 125, 50)))
            .forEach { (text, verdict, colour) ->
                val b = Button(this).apply {
                    this.text = text
                    textSize = 24f
                    setTextColor(Color.WHITE)
                    setBackgroundColor(colour)
                    setOnClickListener { send(text, verdict) }
                }
                buttons += b
                root.addView(b, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f).apply { topMargin = pad })
            }
        status = label("Ready.", 16f, Color.WHITE)
        root.addView(status)
        setContentView(root)
        if (checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT), 1)
        }
    }

    private fun label(s: String, size: Float, colour: Int) = TextView(this).apply {
        text = s
        textSize = size
        setTextColor(colour)
        gravity = Gravity.CENTER_HORIZONTAL
        textAlignment = View.TEXT_ALIGNMENT_CENTER
        setPadding(0, 16, 0, 16)
    }

    private fun send(name: String, verdict: String) {
        buttons.forEach { it.isEnabled = false }
        status.text = "Sending $name..."
        Thread {
            val reply = deliver(verdict)
            val said = when (reply) {
                "shown" -> "Delivered. Their phone is showing your warning."
                "withdrawn" -> "Delivered. Their alert now says you marked the call OK."
                "nothing" -> "Delivered. No alert was raised, so nothing changed."
                "nocall" -> "No call is in progress on their phone. Nothing was shown."
                "nopermission" -> "Allow 'Nearby devices' for this app, then try again."
                "off" -> "Bluetooth is off on this phone."
                "unpaired" -> "Pair this phone with the PHAROS phone in Bluetooth settings first."
                else -> "NOT delivered. Check Bluetooth, keep the phones close, and check PHAROS is running."
            }
            runOnUiThread { status.text = "$name: $said"; buttons.forEach { it.isEnabled = true } }
        }.start()
    }

    /** Tries each paired phone (there is normally one; earbuds and speakers are skipped) -> the reply, or why there is none. */
    @SuppressLint("MissingPermission")
    private fun deliver(verdict: String): String {
        if (checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) return "nopermission"
        val adapter = getSystemService(BluetoothManager::class.java)?.adapter
        if (adapter?.isEnabled != true) return "off"
        val phones = adapter.bondedDevices.filter { it.bluetoothClass?.majorDeviceClass == BluetoothClass.Device.Major.PHONE }
        if (phones.isEmpty()) return "unpaired"
        return phones.firstNotNullOfOrNull { ask(it, verdict) } ?: "unreachable"
    }

    @SuppressLint("MissingPermission")
    private fun ask(phone: BluetoothDevice, verdict: String): String? = try {
        phone.createRfcommSocketToServiceRecord(service).use { link ->
            val watchdog = Timer()
            watchdog.schedule(10000) { runCatching { link.close() } }
            try {
                link.connect()
                link.outputStream.write("$header $verdict\n".toByteArray())
                link.outputStream.flush()
                link.inputStream.bufferedReader().readLine()?.takeIf { it.isNotBlank() }
            } finally {
                watchdog.cancel()
            }
        }
    } catch (e: Exception) {
        null
    }
}
