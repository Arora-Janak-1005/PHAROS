package com.example.pharos

import android.content.Context
import java.util.Locale

/**
 * Every sentence the native side shows (notifications, the engine test result, the reason of a verdict) in English, Hindi and Punjabi.
 * The app screens have their own copy in the ARB files in lib/l10n. The language is the user's saved choice (Settings.lang).
 * Hindi and Punjabi were written without a native reviewer.
 */
object Lang {
    val supported = listOf("en", "hi", "pa")

    /** Used until the user chooses: the phone's language if it is Hindi or Punjabi, else English. */
    fun default(): String = Locale.getDefault().language.takeIf { it in supported } ?: "en"

    fun of(ctx: Context): String = Settings.load(ctx).lang

    fun t(lang: String, key: String, vararg a: Any): String {
        val row = TEXT[key] ?: return key
        val s = row[supported.indexOf(lang).coerceAtLeast(0)].ifBlank { row[0] }
        return if (a.isEmpty()) s else s.format(*a)
    }

    fun t(ctx: Context, key: String, vararg a: Any): String = t(of(ctx), key, *a)

    /** "2 min 10 s", in the chosen language. */
    fun duration(lang: String, ms: Long): String {
        val s = (ms / 1000).coerceAtLeast(0)
        return if (s < 60) t(lang, "d_sec", s) else t(lang, "d_min", s / 60) + if (s % 60 > 0) " " + t(lang, "d_sec", s % 60) else ""
    }

    /**
     * Translates a verdict reason as the engine writes it: "why; why (evidence; evidence)" (pharos/fusion.py SHORT, engine.py evidence).
     * A sentence it does not know stays as the engine wrote it, so a new engine phrase is shown in English rather than lost.
     */
    fun reason(lang: String, en: String): String {
        if (lang == "en") return en
        val open = en.indexOf(" (")
        val nested = open >= 0 && en.endsWith(")")
        val head = if (nested) en.substring(0, open) else en
        val why = head.split("; ").joinToString("; ") { s -> REASONS[s]?.let { t(lang, it) } ?: s }
        if (!nested) return why
        val ev = en.substring(open + 2, en.length - 1).split("; ").joinToString("; ") { evidence(lang, it) }
        return "$why ($ev)"
    }

    /** The alert has room for the two strongest pieces of evidence, plus what the caller named ("mentions: ..."), which the engine lists after them. */
    fun shownEvidence(all: List<String>): List<String> = (all.take(2) + all.filter { it.startsWith("mentions: ") }).distinct()

    private fun evidence(lang: String, s: String): String {
        if (s.startsWith("mentions: ")) return t(lang, "e_mentions") + KINDS.entries.fold(s.removePrefix("mentions")) { out, (en, key) -> out.replace("($en)", "(" + t(lang, key) + ")") }
        QUOTED.forEach { (p, key) -> if (s.startsWith("$p:")) return t(lang, key) + s.removePrefix(p) }
        val m = URGENCY.matchEntire(s) ?: return s
        val parts = m.groupValues[1].split(", ").joinToString(", ") { URGENCY_WORDS[it]?.let { k -> t(lang, k) } ?: it }
        return t(lang, "e_urgency", parts)
    }

    // English sentence (as sent by the engine) -> key
    private val REASONS = mapOf(
        "claims to be an official/bank" to "r_authority",
        "asks for money or fees" to "r_money",
        "tells you to keep it secret / stay on the line" to "r_secret",
        "pressures you to act now" to "r_urgent",
        "asks for OTP/PIN/card details" to "r_otp",
        "asks you to install an app or share your screen" to "r_remote",
        "threatens arrest, blocking or loss" to "r_threat",
        "the caller's voice sounds AI-generated" to "r_voice",
        "you seem to be following their instructions" to "r_comply",
        "Pattern matches known scam calls" to "r_pattern",
    )
    private val TAG = mapOf(
        "r_authority" to "authority", "r_money" to "money", "r_secret" to "secret", "r_urgent" to "urgent", "r_otp" to "otp",
        "r_remote" to "remote", "r_threat" to "threat", "r_voice" to "voice", "r_comply" to "comply",
    )

    /** What the engine said was going on, as short tags for the "what to do now" sheet ("otp,authority"). A sentence it does not know gives no tag. */
    fun tags(en: String): String = en.substringBefore(" (").split("; ").mapNotNull { REASONS[it]?.let(TAG::get) }.joinToString(",")

    private val QUOTED = listOf("based on" to "e_based", "sounds like a known scam" to "e_known")
    private val KINDS = mapOf("app" to "k_app", "organisation" to "k_org", "document" to "k_doc", "credential" to "k_cred")
    private val URGENCY = Regex("the caller's voice got (.+) than earlier in the call")
    private val URGENCY_WORDS = mapOf("faster" to "u_faster", "higher-pitched" to "u_pitch", "louder" to "u_louder")

    // key -> [English, Hindi, Punjabi]
    internal val TEXT: Map<String, List<String>> = mapOf(
        "ch_status" to listOf("Monitoring status", "निगरानी की स्थिति", "ਨਿਗਰਾਨੀ ਦੀ ਸਥਿਤੀ"),
        "ch_alert" to listOf("Scam alerts", "स्कैम अलर्ट", "ਸਕੈਮ ਅਲਰਟ"),
        "ch_alert_desc" to listOf("Warnings shown while a call is in progress", "कॉल के दौरान दिखाई जाने वाली चेतावनियाँ", "ਕਾਲ ਦੌਰਾਨ ਦਿਖਾਈਆਂ ਜਾਣ ਵਾਲੀਆਂ ਚੇਤਾਵਨੀਆਂ"),
        "ch_summary" to listOf("Call summaries", "कॉल का सारांश", "ਕਾਲ ਦਾ ਸਾਰ"),
        "ch_summary_desc" to listOf("What PHAROS found after a call ended", "कॉल खत्म होने के बाद PHAROS ने क्या पाया", "ਕਾਲ ਖ਼ਤਮ ਹੋਣ ਤੋਂ ਬਾਅਦ PHAROS ਨੂੰ ਕੀ ਮਿਲਿਆ"),
        "idle_on" to listOf("Engine on. Waiting for a call", "इंजन चालू है। कॉल का इंतज़ार है", "ਇੰਜਣ ਚਾਲੂ ਹੈ। ਕਾਲ ਦੀ ਉਡੀਕ ਹੈ"),
        "idle_off" to listOf("Engine is off: calls are not checked", "इंजन बंद है: कॉल की जाँच नहीं हो रही", "ਇੰਜਣ ਬੰਦ ਹੈ: ਕਾਲਾਂ ਦੀ ਜਾਂਚ ਨਹੀਂ ਹੋ ਰਹੀ"),
        "idle_unset" to listOf("Engine address not set: calls are not checked", "इंजन का पता नहीं डाला: कॉल की जाँच नहीं हो रही", "ਇੰਜਣ ਦਾ ਪਤਾ ਨਹੀਂ ਪਾਇਆ: ਕਾਲਾਂ ਦੀ ਜਾਂਚ ਨਹੀਂ ਹੋ ਰਹੀ"),
        "call_on" to listOf("Checking this call", "इस कॉल की जाँच हो रही है", "ਇਸ ਕਾਲ ਦੀ ਜਾਂਚ ਹੋ ਰਹੀ ਹੈ"),
        "call_off" to listOf("This call is not being checked (engine is off)", "इस कॉल की जाँच नहीं हो रही (इंजन बंद है)", "ਇਸ ਕਾਲ ਦੀ ਜਾਂਚ ਨਹੀਂ ਹੋ ਰਹੀ (ਇੰਜਣ ਬੰਦ ਹੈ)"),
        "a_scam" to listOf("Likely SCAM call", "संभावित स्कैम कॉल", "ਸੰਭਾਵਿਤ ਸਕੈਮ ਕਾਲ"),
        "a_warn" to listOf("Suspicious call", "संदिग्ध कॉल", "ਸ਼ੱਕੀ ਕਾਲ"),
        "tc_scam" to listOf("Your trusted contact says this is a scam", "आपके भरोसेमंद संपर्क के अनुसार यह स्कैम है", "ਤੁਹਾਡੇ ਭਰੋਸੇਮੰਦ ਸੰਪਰਕ ਮੁਤਾਬਕ ਇਹ ਸਕੈਮ ਹੈ"),
        "tc_warn" to listOf("Your trusted contact says this call is suspicious", "आपके भरोसेमंद संपर्क के अनुसार यह कॉल संदिग्ध है", "ਤੁਹਾਡੇ ਭਰੋਸੇਮੰਦ ਸੰਪਰਕ ਮੁਤਾਬਕ ਇਹ ਕਾਲ ਸ਼ੱਕੀ ਹੈ"),
        "tc_safe" to listOf("Your trusted contact says this call is OK", "आपके भरोसेमंद संपर्क के अनुसार यह कॉल ठीक है", "ਤੁਹਾਡੇ ਭਰੋਸੇਮੰਦ ਸੰਪਰਕ ਮੁਤਾਬਕ ਇਹ ਕਾਲ ਠੀਕ ਹੈ"),
        "tc_ok_title" to listOf("Trusted contact: call is OK", "भरोसेमंद संपर्क: कॉल ठीक है", "ਭਰੋਸੇਮੰਦ ਸੰਪਰਕ: ਕਾਲ ਠੀਕ ਹੈ"),
        "down_title" to listOf("PHAROS is not checking this call", "PHAROS इस कॉल की जाँच नहीं कर रहा", "PHAROS ਇਸ ਕਾਲ ਦੀ ਜਾਂਚ ਨਹੀਂ ਕਰ ਰਿਹਾ"),
        "down_text" to listOf("The scam-detection server is unreachable. Be careful with this call.", "स्कैम पहचानने वाला सर्वर नहीं मिल रहा। इस कॉल में सावधान रहें।", "ਸਕੈਮ ਪਛਾਣਨ ਵਾਲਾ ਸਰਵਰ ਨਹੀਂ ਮਿਲ ਰਿਹਾ। ਇਸ ਕਾਲ ਵਿੱਚ ਸਾਵਧਾਨ ਰਹੋ।"),
        "b_real" to listOf("Real scam", "असली स्कैम", "ਅਸਲੀ ਸਕੈਮ"),
        "b_false" to listOf("False alarm", "झूठा अलार्म", "ਝੂਠਾ ਅਲਾਰਮ"),
        "b_was_scam" to listOf("It was a scam", "यह स्कैम था", "ਇਹ ਸਕੈਮ ਸੀ"),
        "b_was_fine" to listOf("It was fine", "सब ठीक था", "ਸਭ ਠੀਕ ਸੀ"),
        "s_safe_title" to listOf("Call ended: no scam signs", "कॉल खत्म: स्कैम के कोई संकेत नहीं", "ਕਾਲ ਖ਼ਤਮ: ਸਕੈਮ ਦੇ ਕੋਈ ਸੰਕੇਤ ਨਹੀਂ"),
        "s_safe_text" to listOf("PHAROS checked this call (%s) and found nothing suspicious. Was that right?", "PHAROS ने इस कॉल (%s) की जाँच की और कुछ संदिग्ध नहीं मिला। क्या यह सही था?", "PHAROS ਨੇ ਇਸ ਕਾਲ (%s) ਦੀ ਜਾਂਚ ਕੀਤੀ ਅਤੇ ਕੁਝ ਸ਼ੱਕੀ ਨਹੀਂ ਮਿਲਿਆ। ਕੀ ਇਹ ਸਹੀ ਸੀ?"),
        "s_warn_title" to listOf("Call ended: it looked suspicious", "कॉल खत्म: यह संदिग्ध लगी", "ਕਾਲ ਖ਼ਤਮ: ਇਹ ਸ਼ੱਕੀ ਲੱਗੀ"),
        "s_scam_title" to listOf("Call ended: likely scam", "कॉल खत्म: संभावित स्कैम", "ਕਾਲ ਖ਼ਤਮ: ਸੰਭਾਵਿਤ ਸਕੈਮ"),
        "s_flag_text" to listOf("%s\nCall length: %s. Was PHAROS right?", "%s\nकॉल की अवधि: %s। क्या PHAROS सही था?", "%s\nਕਾਲ ਦੀ ਮਿਆਦ: %s। ਕੀ PHAROS ਸਹੀ ਸੀ?"),
        "thanks" to listOf("Thanks, noted. This helps PHAROS learn.", "धन्यवाद, दर्ज कर लिया। इससे PHAROS को सीखने में मदद मिलती है।", "ਧੰਨਵਾਦ, ਦਰਜ ਕਰ ਲਿਆ। ਇਸ ਨਾਲ PHAROS ਨੂੰ ਸਿੱਖਣ ਵਿੱਚ ਮਦਦ ਮਿਲਦੀ ਹੈ।"),
        "d_min" to listOf("%d min", "%d मिनट", "%d ਮਿੰਟ"),
        "d_sec" to listOf("%d s", "%d सेकंड", "%d ਸਕਿੰਟ"),
        "sim_alert" to listOf("Caller is asking for an OTP and urgency (simulated alert).", "कॉल करने वाला OTP माँग रहा है और जल्दी मचा रहा है (नकली अलर्ट)।", "ਕਾਲ ਕਰਨ ਵਾਲਾ OTP ਮੰਗ ਰਿਹਾ ਹੈ ਅਤੇ ਕਾਹਲੀ ਕਰਵਾ ਰਿਹਾ ਹੈ (ਨਕਲੀ ਅਲਰਟ)।"),
        "eng_enter" to listOf("Enter the engine address first", "पहले इंजन का पता डालें", "ਪਹਿਲਾਂ ਇੰਜਣ ਦਾ ਪਤਾ ਪਾਓ"),
        "eng_http" to listOf("Server answered HTTP %d", "सर्वर ने HTTP %d जवाब दिया", "ਸਰਵਰ ਨੇ HTTP %d ਜਵਾਬ ਦਿੱਤਾ"),
        "eng_token" to listOf("Reachable, but the access token is wrong", "सर्वर मिल गया, पर एक्सेस टोकन गलत है", "ਸਰਵਰ ਮਿਲ ਗਿਆ, ਪਰ ਐਕਸੈਸ ਟੋਕਨ ਗ਼ਲਤ ਹੈ"),
        "eng_ready" to listOf("Engine ready: %s on %s", "इंजन तैयार है: %s, %s पर", "ਇੰਜਣ ਤਿਆਰ ਹੈ: %s, %s ਉੱਤੇ"),
        "x_indic" to listOf("Indic", "हिंदी/पंजाबी", "ਹਿੰਦੀ/ਪੰਜਾਬੀ"),
        "x_voice" to listOf("voice check", "आवाज़ की जाँच", "ਆਵਾਜ਼ ਦੀ ਜਾਂਚ"),
        "x_learn" to listOf("learning", "सीखना", "ਸਿੱਖਣਾ"),
        "c_host" to listOf("address not found", "पता नहीं मिला", "ਪਤਾ ਨਹੀਂ ਮਿਲਿਆ"),
        "c_timeout" to listOf("no answer", "कोई जवाब नहीं", "ਕੋਈ ਜਵਾਬ ਨਹੀਂ"),
        "c_refused" to listOf("connection refused", "कनेक्शन अस्वीकार", "ਕਨੈਕਸ਼ਨ ਅਸਵੀਕਾਰ"),
        "eng_unreach" to listOf("Cannot reach the engine (%s)", "इंजन तक नहीं पहुँच पा रहे (%s)", "ਇੰਜਣ ਤੱਕ ਨਹੀਂ ਪਹੁੰਚ ਸਕੇ (%s)"),
        "r_authority" to listOf("claims to be an official/bank", "खुद को अधिकारी या बैंक बता रहा है", "ਆਪਣੇ ਆਪ ਨੂੰ ਅਧਿਕਾਰੀ ਜਾਂ ਬੈਂਕ ਦੱਸ ਰਿਹਾ ਹੈ"),
        "r_money" to listOf("asks for money or fees", "पैसे या फ़ीस माँग रहा है", "ਪੈਸੇ ਜਾਂ ਫ਼ੀਸ ਮੰਗ ਰਿਹਾ ਹੈ"),
        "r_secret" to listOf("tells you to keep it secret / stay on the line", "बात छिपाने या फ़ोन न काटने को कह रहा है", "ਗੱਲ ਲੁਕਾਉਣ ਜਾਂ ਫ਼ੋਨ ਨਾ ਕੱਟਣ ਲਈ ਕਹਿ ਰਿਹਾ ਹੈ"),
        "r_urgent" to listOf("pressures you to act now", "आप पर तुरंत कदम उठाने का दबाव डाल रहा है", "ਤੁਹਾਡੇ ਉੱਤੇ ਹੁਣੇ ਕਦਮ ਚੁੱਕਣ ਦਾ ਦਬਾਅ ਪਾ ਰਿਹਾ ਹੈ"),
        "r_otp" to listOf("asks for OTP/PIN/card details", "OTP, PIN या कार्ड की जानकारी माँग रहा है", "OTP, PIN ਜਾਂ ਕਾਰਡ ਦੀ ਜਾਣਕਾਰੀ ਮੰਗ ਰਿਹਾ ਹੈ"),
        "r_remote" to listOf("asks you to install an app or share your screen", "ऐप इंस्टॉल करने या स्क्रीन साझा करने को कह रहा है", "ਐਪ ਇੰਸਟਾਲ ਕਰਨ ਜਾਂ ਸਕ੍ਰੀਨ ਸਾਂਝੀ ਕਰਨ ਲਈ ਕਹਿ ਰਿਹਾ ਹੈ"),
        "r_threat" to listOf("threatens arrest, blocking or loss", "गिरफ़्तारी, खाता बंद होने या नुकसान की धमकी दे रहा है", "ਗ੍ਰਿਫ਼ਤਾਰੀ, ਖਾਤਾ ਬੰਦ ਹੋਣ ਜਾਂ ਨੁਕਸਾਨ ਦੀ ਧਮਕੀ ਦੇ ਰਿਹਾ ਹੈ"),
        "r_voice" to listOf("the caller's voice sounds AI-generated", "कॉल करने वाले की आवाज़ AI से बनी लग रही है", "ਕਾਲ ਕਰਨ ਵਾਲੇ ਦੀ ਆਵਾਜ਼ AI ਨਾਲ ਬਣੀ ਲੱਗ ਰਹੀ ਹੈ"),
        "r_comply" to listOf("you seem to be following their instructions", "ऐसा लग रहा है कि आप उनके निर्देश मान रहे हैं", "ਇੰਝ ਲੱਗ ਰਿਹਾ ਹੈ ਕਿ ਤੁਸੀਂ ਉਨ੍ਹਾਂ ਦੀਆਂ ਹਦਾਇਤਾਂ ਮੰਨ ਰਹੇ ਹੋ"),
        "r_pattern" to listOf("Pattern matches known scam calls", "यह कॉल जाने-पहचाने स्कैम कॉल जैसी है", "ਇਹ ਕਾਲ ਜਾਣੇ-ਪਛਾਣੇ ਸਕੈਮ ਕਾਲਾਂ ਵਰਗੀ ਹੈ"),
        "e_based" to listOf("based on", "आधार", "ਆਧਾਰ"),
        "e_mentions" to listOf("mentions", "ज़िक्र", "ਜ਼ਿਕਰ"),
        "k_app" to listOf("app", "ऐप", "ਐਪ"),
        "k_org" to listOf("organisation", "संस्था", "ਸੰਸਥਾ"),
        "k_doc" to listOf("document", "दस्तावेज़", "ਦਸਤਾਵੇਜ਼"),
        "k_cred" to listOf("credential", "गोपनीय जानकारी", "ਗੁਪਤ ਜਾਣਕਾਰੀ"),
        "e_known" to listOf("sounds like a known scam", "जाने-पहचाने स्कैम जैसा लगता है", "ਜਾਣੇ-ਪਛਾਣੇ ਸਕੈਮ ਵਰਗਾ ਲੱਗਦਾ ਹੈ"),
        "e_urgency" to listOf("the caller's voice got %s than earlier in the call", "कॉल करने वाला पहले से ज़्यादा %s बोलने लगा", "ਕਾਲ ਕਰਨ ਵਾਲਾ ਪਹਿਲਾਂ ਨਾਲੋਂ ਵੱਧ %s ਬੋਲਣ ਲੱਗ ਪਿਆ"),
        "u_faster" to listOf("faster", "तेज़", "ਤੇਜ਼"),
        "u_pitch" to listOf("higher-pitched", "ऊँचे सुर में", "ਉੱਚੀ ਸੁਰ ਵਿੱਚ"),
        "u_louder" to listOf("louder", "ज़ोर से", "ਜ਼ੋਰ ਨਾਲ"),
    )
}
