package com.example.pharos

import android.Manifest
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothServerSocket
import android.bluetooth.BluetoothSocket
import android.content.Context
import android.content.pm.PackageManager
import java.io.File
import java.util.Timer
import java.util.UUID
import kotlin.concurrent.schedule

/**
 * Trusted contact warning: ONE paired phone (a family member's) can warn the user during a call, over Bluetooth.
 * The sender is the separate app in android/trusted. Every notification it causes says that the trusted contact said it, and it never
 * changes what the engine found: the engine's verdicts, score, learning and call result are untouched.
 *
 * This phone listens while PharosService runs, and answers only the address set from a computer (the service is not exported; "" = off):
 *   am start-foreground-service -n <pkg>/.PharosService -a pharos.CONFIG --es trustedContact AA:BB:CC:DD:EE:FF
 * One line each way: "PHAROS-TC1 scam|warn|safe" -> "shown" | "withdrawn" | "nothing" | "nocall" | "bad".
 */
object TrustedContact {
    val SERVICE: UUID = UUID.fromString("7b0c6f52-2f1a-4d0e-9a3b-5b8f1c2d9e41") // also in android/trusted
    const val HEADER = "PHAROS-TC1"

    /** The verdict in a received line, or null for anything else. */
    fun parse(line: String): String? =
        line.trim().split(" ").takeIf { it.size == 2 && it[0] == HEADER }?.get(1)?.takeIf { it in setOf("scam", "warn", "safe") }

    private fun sp(c: Context) = c.getSharedPreferences("pharos", Context.MODE_PRIVATE)
    fun address(c: Context): String = sp(c).getString("trustedContact", "") ?: ""
    fun setAddress(c: Context, a: String) {
        val clean = a.trim().uppercase()
        if (clean.isEmpty() || Regex("^([0-9A-F]{2}:){5}[0-9A-F]{2}$").matches(clean)) {
            sp(c).edit().putString("trustedContact", clean).apply()
            Bridge.log("[TRUSTED CONTACT] " + if (clean.isEmpty()) "switched off" else "set")
        }
    }

    /** What to do with a received verdict; also the record of what the trusted contact sent, kept apart from the engine's. */
    fun deliver(ctx: Context, said: String): String {
        val id = Status.callId
        val reply = if (Status.call == "none") "nocall" else Alerts.trusted(ctx, id, said)
        Bridge.log("[TRUSTED CONTACT] sent '$said' -> $reply (call $id)")
        runCatching { File(ctx.filesDir, "trusted_contact.log").appendText("${System.currentTimeMillis()} call=$id said=$said result=$reply\n") }
        return reply
    }
}

/**
 * The parts of the current call's alert: what the engine found and, apart from it, what the trusted contact said. No Android types, so it is unit-tested.
 */
class CallAlert {
    var callId = ""; private set
    var engine = "safe"; private set
    var engineReason = ""; private set
    /** "" | "scam" | "warn" | "safe": the trusted contact's latest word on this call. */
    var contact = ""; private set

    fun start(id: String) { callId = id; engine = "safe"; engineReason = ""; contact = "" }

    /** A new engine alert is news: it replaces an earlier "OK" from the contact, but not an earlier warning. */
    fun fromEngine(id: String, level: String, reason: String) {
        if (id != callId) start(id)
        engine = level; engineReason = reason
        if (contact == "safe") contact = ""
    }

    /** -> false when the contact says "OK" and no alert has been raised in this call: there is nothing to withdraw, so nothing happens. */
    fun fromContact(id: String, said: String): Boolean {
        if (id != callId) start(id)
        if (said == "safe" && engine == "safe" && contact !in setOf("scam", "warn")) return false
        contact = said
        return true
    }

    /** The level to show: the stronger of the two, unless the contact has said the call is OK. */
    fun level(): String = if (contact == "safe") "safe" else listOf(engine, contact).maxByOrNull { rank(it) }!!

    private fun rank(l: String) = when (l) { "scam" -> 2; "warn" -> 1; else -> 0 }
}

/** The Bluetooth side. One connection at a time; a connection from any other device is dropped without an answer. */
class TrustedContactListener(private val ctx: Context) {
    @Volatile private var running = true
    @Volatile private var server: BluetoothServerSocket? = null
    private val thread = Thread(::loop, "pharos-trusted")

    fun start() = thread.start()

    fun stop() {
        running = false
        runCatching { server?.close() }
        thread.interrupt()
    }

    private fun loop() {
        while (running) {
            try {
                val adapter = ctx.getSystemService(BluetoothManager::class.java)?.adapter
                val ready = TrustedContact.address(ctx).isNotEmpty() && adapter?.isEnabled == true &&
                    ctx.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED
                if (!ready) { Thread.sleep(3000); continue }
                val s = server ?: adapter!!.listenUsingRfcommWithServiceRecord("PHAROS trusted contact", TrustedContact.SERVICE).also {
                    server = it
                    Bridge.log("[TRUSTED CONTACT] listening")
                }
                serve(s.accept())
            } catch (e: InterruptedException) {
                return
            } catch (e: Exception) { // Bluetooth switched off, permission withdrawn, a link that dropped: open a fresh socket after a pause
                runCatching { server?.close() }
                server = null
                if (running) try { Thread.sleep(3000) } catch (i: InterruptedException) { return }
            }
        }
    }

    private fun serve(link: BluetoothSocket) {
        val watchdog = Timer()
        watchdog.schedule(6000) { runCatching { link.close() } } // a sender that stalls must not block the next warning
        try {
            if (link.remoteDevice.address != TrustedContact.address(ctx)) {
                Bridge.log("[TRUSTED CONTACT] refused a device that is not the trusted contact")
                return
            }
            val line = StringBuilder()
            while (line.length < 40) {
                val b = link.inputStream.read()
                if (b < 0 || b == '\n'.code) break
                line.append(b.toChar())
            }
            val said = TrustedContact.parse(line.toString())
            val reply = if (said == null) "bad" else TrustedContact.deliver(ctx, said)
            link.outputStream.write("$reply\n".toByteArray())
            link.outputStream.flush()
            runCatching { link.inputStream.read() } // wait for the sender to hang up, so the reply is not cut off
        } catch (e: Exception) {
            Bridge.log("[TRUSTED CONTACT] link error: ${e.javaClass.simpleName}")
        } finally {
            watchdog.cancel()
            runCatching { link.close() }
        }
    }
}
