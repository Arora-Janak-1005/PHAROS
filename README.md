# PHAROS - Phoning Hazards & Real-time Operational Security

Real-time detection of scam / voice-phishing calls (Punjabi, English, Hindi). This repo is the **Android app**:
it detects a live call, captures the audio, cuts it into short chunks and hands them to the AI engine,
then warns the user. The AI engine itself is separate and plugs into one interface (see below).

Target device: rooted Android 12+ (developed on a Galaxy M33 5G, Android 14, Magisk).

## How it works

```
call connects ──► PharosService (foreground, always on)
                   watches AudioManager mode: IN_CALL = cellular, IN_COMMUNICATION = VoIP (WhatsApp, Meet, ...)
                        │
                        ▼
                  CallRecorder ── AudioRecord 16 kHz mono ── chunks of N seconds
                        │            cellular: two aligned tracks, "remote" (VOICE_DOWNLINK = the other
                        │            party) and "local" (VOICE_UPLINK = you); fallbacks end at the mic
                        ▼
                  ChunkSink(s) ──► AI engine (EngineSink -> HTTP server)  ──► Verdicts.report(...)
                                                                   │
                                          heads-up notification + vibration + dashboard banner
```

* Call detection uses the audio mode, not notification text, so it works for every VoIP app in any language
  and only fires once the call is actually connected.
* If the chosen audio source can't open, or returns exact digital silence for 8 s, capture falls back
  `preferred -> MIC -> VOICE_COMMUNICATION` and logs it.
* Raw call audio is **not stored** unless "Keep chunks on disk (debug)" is on in Preferences.

## Why root is needed (and what it does)

Android only lets *system* components capture the far end of a call (`VOICE_CALL`, `VOICE_UPLINK`,
`VOICE_DOWNLINK`, `REMOTE_SUBMIX` need `CAPTURE_AUDIO_OUTPUT`, a privileged permission). Root alone does not
change that; the APK must be installed as a privileged app. `tools/privapp.sh` does it with a systemless
Magisk module (nothing on `/system` is modified):

```bash
flutter build apk --release --target-platform android-arm64
tools/privapp.sh install --reboot     # approve the Magisk prompt on the phone
tools/privapp.sh grant                # runtime permissions + battery exemption
tools/privapp.sh status
tools/privapp.sh remove --reboot      # to undo
```

Without it the app still runs, but only mic-type sources are available (the caller is audible only on speaker).

## Capture Lab (do this first on a new phone)

Which sources really deliver call audio is decided by the phone's audio HAL, so it is measured, not assumed.
Drawer -> **Capture Lab**: start a call, press RUN, and each source is recorded for 3 s and classified
AUDIO / SILENT / UNAVAILABLE. Pick the best one for cellular and for VoIP. WAVs are saved to
`Android/data/com.example.pharos/files/probe` (`adb pull` to listen).

## Verified on a real phone (Galaxy M33 5G, Exynos 1280, Android 14, Magisk)

| Check | Result |
|-------|--------|
| Normal install, call-audio sources | `VOICE_CALL / UPLINK / DOWNLINK / REMOTE_SUBMIX` fail to open; mic-type sources work |
| Privileged install (`tools/privapp.sh`) | boots normally; all four call sources open |
| Live **outgoing cellular call** (Airtel), mixed track | auto-detected, `VOICE_CALL` opened with no fallback, 10 chunks (5 s), ring-back and **both parties' voices** captured, call audio unaffected |
| Live call, **separate caller / you tracks** | `VOICE_DOWNLINK` and `VOICE_UPLINK` open together; 13 + 13 time-aligned chunks. Other party alone averaged -30 dB on `remote` and -96 dB on `local`; you alone -31 dB on `local` and -73 dB (noise floor) on `remote`; sample correlation 0.000, overlap 13% (faint leak only) |
| Alerts | heads-up notification, dashboard banner and alarm-class vibration confirmed |

Behaviours to know about:
* For an **outgoing** call the audio mode flips to "in call" at dial time, so capture starts at dial and the first
  chunks contain digital silence and ring-back tone. Incoming calls only switch after you answer. The engine can
  ignore chunks that are silent or purely tonal (`chunk.rmsDb` is provided), or gate on call state later.
* `VOICE_UPLINK` is gated by the modem: it is exact digital zeros whenever you are silent (about 77% of the
  `local` samples in the test). That is normal, not a fault; treat zero chunks as "user not speaking".
  `VOICE_DOWNLINK` keeps a faint noise floor (about -72 dB) when the other party is silent.
* Not yet tested live: an **incoming** call and VoIP. `tools/call_test_run.sh <number>` re-runs the measured call
  test: it dials from the phone, turns the screen off, and records the whole call with the normal pipeline
  (add `probe` as a second argument to instead measure every source at once with loudness timelines).
* adb tip: tick "Always allow from this computer" on the phone, otherwise every adb restart shows the phone as
  `offline`/`unauthorized`.

## Plugging in the AI engine

Everything the engine needs is in [`Sinks.kt`](android/app/src/main/kotlin/com/example/pharos/Sinks.kt) and
[`Alerts.kt`](android/app/src/main/kotlin/com/example/pharos/Alerts.kt).

```kotlin
class MyEngine : ChunkSink {
    override fun onCallStart(callId: String, kind: String) { /* reset per-call state; kind = cellular | voip */ }
    override fun onChunk(chunk: AudioChunk) {
        // chunk.pcm: ShortArray, 16 kHz mono PCM16, chunkSec seconds (Preferences: 3 / 5 / 10, optional 1 s overlap; the default is 3 s with 1 s overlap, the fastest setting that kept up with the engine in the measured sweep)
        // chunk.channel: "remote" (the other party: analyse this for scam / deepfake), "local" (the user),
        //                or "mixed" (both together, used when splitting is off or unavailable)
        // chunk.index: the SAME index on remote and local covers the same moment of the call
        // chunk.startMs, chunk.source, chunk.isFinal (short tail when the call ends)
        Verdicts.report(ctx, chunk.callId, "scam", 0.93, "Caller asks for an OTP and creates urgency")
    }
    override fun onCallEnd(callId: String) {}
}
// register once, e.g. in MainActivity.configureFlutterEngine:
Sinks.extra.add(MyEngine())
```

Calls are made on one worker thread, in order, never on the audio thread, so a slow model queues chunks instead of
dropping audio (a warning is logged if more than 20 are waiting). `level` is `"safe" | "warn" | "scam"`;
`warn`/`scam` raise a heads-up notification and vibration.

### Built-in engine hook (HTTP)

`EngineSink` is the ready-made sink for the PHAROS engine server ([PHAROS-AI-Engine](https://github.com/NamanmeetSingh/PHAROS-AI-Engine), `pharos-engine/server.py`). It is
**off by default**: Settings > AI engine > "Send call audio to the engine" (asks for consent every time it is switched
on) plus the server address and access token. Each chunk is POSTed as raw PCM16 to `/v1/chunk?call=&index=&channel=&start_ms=`
with an `X-Pharos-Token` header; the JSON verdict comes back and is shown through `Verdicts.report` when the level rises
(safe -> warn -> scam). Silent chunks (the modem-gated `VOICE_UPLINK`) are not sent. It has its own thread, so a slow
server never delays capture or the other sinks. The manifest declares `INTERNET` and a network security config that allows plain http only to this phone itself (`127.0.0.1`, e.g. a laptop engine over USB with `adb reverse tcp:8765 tcp:8765`); anything else must be https (the Colab tunnel is). Nothing is sent unless the switch is on.

**Save & test connection** (Settings > AI engine) checks the address and token and reports what the server runs (ASR, GPU, Indic, voice check, learning). While a call is analysed, the dashboard shows an **Engine** card: online with the round-trip time and the last words heard, or *unreachable*. If two chunks in a row fail, the phone shows one heads-up notification ("PHAROS is not checking this call") so a silent outage is never mistaken for a safe call; it clears when the engine answers again.

The alert card on the dashboard has **Real scam / False alarm** buttons. They POST the user's verdict to `/v1/feedback`
(`EngineSink.feedback`); a server started with `PHAROS_ADAPT=1` uses it to tune how sensitive it is for this user
(a small bandit over three threshold presets, see `pharos-engine/pharos/feedback.py`). Without the engine switched on the buttons do nothing.

Deployment runbook (build, install, engine hosting, privacy, troubleshooting): `pharos-engine/DEPLOY.md` in the engine repository.

### What changed with engine v2.2, and why

| Change in the app | Why |
|---|---|
| An alert shows the two strongest pieces of evidence **plus** `mentions: ...` when the engine sends it (`Lang.shownEvidence`) | Engine v2.2 names what the caller mentioned (app, organisation, document). The app showed only the first two evidence lines and that line comes after them, so it would almost never have appeared |
| `mentions` and the four kinds (app, organisation, document, credential) are translated into Hindi and Punjabi (`Lang.kt`, tested in `LangTest.kt`) | Same rule as every other alert phrase. Written without a native reviewer |

Nothing else changes on the phone. The v2.2 additions run on the server: the same **Real scam / False alarm** buttons now also update the model weights when the server has online learning on, and the extra `uncertainty` field in the response is ignored by the app.

## What the user sees (v1.3)

* **Home status that tells the truth.** A banner under the user's name says *Protected* only when everything is true right now: microphone allowed, the
  listening service running, the engine switch on, an address and token saved, and the engine answering with that token (it is tested whenever the screen
  opens or is resumed). Otherwise it says *Not protected* (or *Protection limited* when only notifications or call-audio capture are missing), gives the
  first reason in plain words and a one-tap fix: allow the microphone, start listening, turn the engine on (with the consent dialog), set the engine, check again.
  The persistent notification says the same (`Engine on. Waiting for a call` / `Engine is off: calls are not checked`).
  The logic is `lib/protection.dart` (`Snapshot`), tested in `test/features_test.dart`.
* **Setup checklist** (a button next to Open Dashboard, also in the drawer): microphone, notifications, phone/SIM number, background use, call-audio capture,
  engine address and token (with a live test), and the engine switch. Each row shows done / not done and fixes itself with one tap, with a plain explanation of what PHAROS does with a call.
* **Alerts that belong to one call.** The alert notification disappears by itself after 60 s (`Alerts.ALERT_TTL_MS`) and everything from the previous call
  (alert, outage notice, summary) is cleared when the next call starts. An answer from the engine that arrives after a newer call has started is dropped
  (`Status.callId`). The dashboard's verdict card is cleared at the start of the next call too.
* **Answer buttons and a call summary.** The alert has **Real scam / False alarm** buttons (they answer for that call), and when the call ends a summary
  notification says what PHAROS found (level, reasons, call length) with the same two buttons (*It was a scam / It was fine* for a call it judged safe).
  It stays for 30 min or until the next call starts; pressing a button sends the answer to the engine (`/v1/feedback`) and shows a short thank-you.
  The summary is only posted when the engine actually answered at least once.
* **Contact us** (drawer): a query form (type + message, 10-300 characters) with a live preview of the exact SMS. It opens the messaging app with the text
  ready for **7973412719** and the user taps send. The app has no SMS permission and never sends a text by itself. The SMS is always English:
  `PHAROS QUERY / Type / Name / Mobile / App / Message`.
* **What to do now.** After a SCAM verdict the dashboard's alert card has a **What to do now** button, and the home screen shows a red card for 30 minutes
  (it is also what the summary notification opens). The sheet gives advice for what that call actually did (it picks lines by the tactics the engine named: OTP/PIN
  request, money, install/screen share, threats, secrecy, impersonation, urgency, synthetic voice) and two buttons: the **1930** cyber-fraud helpline (opens the
  dialer, the user presses call) and **cybercrime.gov.in**. Tags come from `Lang.tags()` (native) and `lib/advice.dart`; the advice is also in Hindi and Punjabi.
* **Accounts.** The password field has a show/hide eye; a password is any 8+ characters (the letters-and-digits-only rule is gone). Profile has **Change name**
  and **Change password** (asks for the current password first). Existing accounts are unaffected.
* **Developer tools** (`lib/developer.dart`): the Developer tools screen (device/app info, test notifications including the summary and the engine-down notice,
  test capture, keep-chunks switch, Capture Lab, a copyable log), plus the Capture Lab link, the keep-chunks switch and the dashboard's log and test buttons, are
  shown only when the signed-in SIM number is **9773732208** (+91 97737 32208). The number is read from the SIM; the name is not used because anyone can type a name.
  This hides the tools from other users, it is not a security boundary. Everyone else gets a cleaner dashboard.

* **English, Hindi and Punjabi.** Preferences > Language (also on the checklist). The choice is saved with the other preferences (native `Settings.lang`), so the
  notifications, the engine test result and the reason of every alert (translated from the engine's wording in `Lang.kt`) follow it too. Before the user
  chooses, the phone's own language is used if it is Hindi or Punjabi. UI strings are in `lib/l10n/*.arb`, native ones in `Lang.kt`; tests fail if a language is missing a string.
  The Hindi and Punjabi were written without a native reviewer: have a native speaker read them before the demo. The Capture Lab stays English (a developer tool),
  and what was heard on the call is shown exactly as heard.

## Trusted contact warning (v1.4)

A human fail-safe beside the engine: one paired phone, belonging to someone the user trusts, can warn them **during a call** over Bluetooth. It works even when the engine server is slow, unreachable or wrong. **It is a person's opinion, not a detection**, and the app says so on every notification it causes. When showing PHAROS to anyone, present it as that.

* The trusted contact's phone runs a separate three-button app, `android/trusted` ("PHAROS Trusted Contact"): **Scam**, **Suspicious**, **Not a scam**. It says whether the warning was delivered.
* **Scam / Suspicious:** the usual PHAROS alert, whose first line is *Your trusted contact says this is a scam* (or *...says this call is suspicious*). If the engine had found something too, its reason follows on its own line, marked `PHAROS:`.
* **Not a scam:** if an alert was raised in this call, by the engine or by the contact, it is replaced by *Your trusted contact says this call is OK*. If none was raised, nothing happens. A later, new engine alert is still shown.
* **The engine's result is never changed:** verdicts, score, learning, the dashboard and the call summary's title stay the engine's own. The summary adds the contact's line. What the contact sent is logged apart (`[TRUSTED CONTACT]` in the log, `files/trusted_contact.log`).
* Outside a call nothing is shown. The PHAROS phone answers only the one address it was told to trust, over a paired (encrypted) link; it listens only while the PHAROS service runs. There is no screen for this on the PHAROS phone, so it can only be set up or switched off from a computer.

Setup (once):

1. `(cd android && ./gradlew :trusted:assembleRelease)`, then install `build/trusted/outputs/apk/release/trusted-release.apk` on the trusted contact's phone and allow **Nearby devices**.
2. Pair the two phones in Bluetooth settings.
3. On the PHAROS phone: `adb shell pm grant com.example.pharos android.permission.BLUETOOTH_CONNECT`
4. Name the trusted phone by its Bluetooth address (rooted phone; `""` switches the feature off):
   `adb shell "su -c 'am start-foreground-service -n com.example.pharos/.PharosService -a pharos.CONFIG --es trustedContact AA:BB:CC:DD:EE:FF'"`

## Build

Needs Flutter 3.44 (Dart 3.12), JDK 17+, Android SDK 36. If Gradle says it needs JVM 17, point `JAVA_HOME` at a JDK 17 for that shell.

```bash
flutter pub get
flutter analyze && flutter test
(cd android && ./gradlew :app:testDebugUnitTest)   # chunker + WAV unit tests
flutter run                                  # or: flutter build apk --debug
```

## Layout

| Path | What |
|------|------|
| `android/.../PharosService.kt` | always-on foreground service, call detection |
| `android/.../CallRecorder.kt` | AudioRecord loop, source fallback, chunking |
| `android/.../Audio.kt` | sources, settings, PCM/WAV helpers, `ChunkAssembler` |
| `android/.../Sinks.kt`, `Alerts.kt` | AI-engine hook, notifications/vibration |
| `android/.../TrustedContact.kt`, `android/trusted/` | trusted contact warning: the listener, and the three-button sender app |
| `android/.../Probe.kt` | Capture Lab measurements |
| `lib/native/pharos_native.dart` | Flutter <-> service bridge |
| `lib/screens/` | dashboard, Capture Lab, preferences, auth, credits |
| `tools/privapp.sh` | privileged-app install via Magisk |

## Known limits

* Android only (iOS cannot capture call audio).
* After a reboot the service starts when the app is opened; Android 14/15 restrict starting a microphone service from boot.
* Login is a local account, one per SIM number, with no server. The mobile number is never typed: the sign-in screen reads the SIMs in the phone (Phone permission; one SIM is shown, several give a dropdown) and an account can only be created for, or opened with, a SIM that is in the phone. Sign-up asks for a name (shown on the welcome screen instead of "PHAROS AGENT") and a password; the name and the password (salted, iterated SHA-256, never the password itself) are kept in the app's private storage. "Forgot password" sets a new password for the selected SIM number and keeps the name; it needs that SIM to be in the phone, and the phone's own lock screen is the outer gate. A SIM that does not publish its number (the number is read from the SIM or, on Android 13+, from the carrier's IMS registration) cannot be used to sign in.
* Separate caller / you tracks are cellular only; VoIP calls are still one mixed track (not yet tested).
