package com.example.pharos

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        EventChannel(messenger, "pharos/events").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, events: EventChannel.EventSink?) = Bridge.attach(events)
            override fun onCancel(args: Any?) = Bridge.attach(null)
        })

        MethodChannel(messenger, "pharos/control").setMethodCallHandler { call, result ->
            when (call.method) {
                "startService" ->
                    if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
                        result.error("NO_MIC", "RECORD_AUDIO is not granted", null)
                    } else {
                        PharosService.start(this); result.success(null)
                    }
                "stopService" -> { PharosService.stop(this); result.success(null) }
                "forceStart" -> { PharosService.start(this, PharosService.FORCE_START); result.success(null) }
                "forceStop" -> { PharosService.start(this, PharosService.FORCE_STOP); result.success(null) }
                "status" -> result.success(Status.toMap(this))
                "setConfig" -> {
                    Settings.save(this, call.arguments as Map<*, *>)
                    PharosService.refresh(this) // the notification text and channel names follow engine on/off and the language
                    result.success(Settings.load(this).toMap())
                }
                "runProbe" -> { Probe.run(applicationContext); result.success(null) }
                "sendFeedback" -> {
                    EngineSink.feedback(applicationContext, call.argument<String>("callId") ?: "", call.argument<String>("label") ?: "")
                    result.success(null)
                }
                "testEngine" -> {
                    val cfg = Settings.load(this)
                    Thread {
                        val (ok, msg) = if (cfg.engineUrl.isBlank()) false to Lang.t(cfg.lang, "eng_enter") else EngineSink.test(cfg.engineUrl, cfg.engineToken, cfg.lang)
                        runOnUiThread { result.success(mapOf("ok" to ok, "msg" to msg)) }
                    }.start()
                }
                "sims" ->
                    try {
                        if (!Sims.allowed(this)) throw SecurityException("The Phone permission is not granted")
                        result.success(Sims.list(this))
                    } catch (e: SecurityException) {
                        result.error("NO_PHONE", e.message, null)
                    }
                // Opens the messaging app with the text ready; the user taps send. No SMS permission is needed or requested.
                "composeSms" -> {
                    val i = Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:" + Uri.encode(call.argument<String>("number") ?: "")))
                        .putExtra("sms_body", call.argument<String>("body") ?: "")
                    result.success(try { startActivity(i); true } catch (e: Exception) { false })
                }
                "simulateAlert" -> {
                    Verdicts.report(
                        applicationContext, "test", call.argument<String>("level") ?: "warn",
                        call.argument<Double>("score") ?: 0.9,
                        call.argument<String>("reason") ?: Lang.t(this, "sim_alert"),
                        if ((call.argument<String>("level") ?: "warn") == "scam") "otp,authority,urgent" else "",
                    )
                    result.success(null)
                }
                // Developer tools: show what the call summary and the "engine unreachable" notice look like.
                "simulateSummary" -> {
                    val level = call.argument<String>("level") ?: "scam"
                    Alerts.summary(
                        applicationContext, "test", level,
                        if (level == "safe") "" else "asks for OTP/PIN/card details; claims to be an official/bank (based on: \"right away please do that\")",
                        83_000L,
                    )
                    result.success(null)
                }
                "simulateDown" -> { Alerts.engineDown(applicationContext); result.success(null) }
                else -> result.notImplemented()
            }
        }
    }
}
