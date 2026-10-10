import 'package:flutter/material.dart';
import '../tracking.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../native/pharos_native.dart';
import '../user_session.dart';

/// Where questions, problems and suggestions are sent (as an SMS).
const supportNumber = '7973412719';

/// The SMS the team receives. Always English so it can be read at the other end whatever language the app was in; only the message is the user's own words.
String queryTemplate({required String type, required String name, required String mobile, required String version, required String message}) =>
    'PHAROS QUERY\nType: $type\nName: $name\nMobile: $mobile\nApp: $version\nMessage: ${message.trim()}';

/// "Contact us": a standard query form. It opens the messaging app with the SMS ready; the user taps send (so no SMS permission is needed).
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  static const _types = ['Question', 'Problem', 'Suggestion', 'Other'];
  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  String _type = _types.first;
  String _version = '?';

  @override
  void initState() {
    super.initState();
    PharosNative.status().then((s) {
      if (mounted) setState(() => _version = (s['version'] as String?) ?? '?');
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  String get _body => queryTemplate(
        type: _type,
        name: UserSession.name,
        mobile: UserSession.mobileNumber.isEmpty ? '-' : UserSession.mobileNumber,
        version: _version,
        message: _message.text.isEmpty ? '...' : _message.text,
      );

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final body = _body;
    if (!await PharosNative.composeSms(supportNumber, body)) {
      await Clipboard.setData(ClipboardData(text: body));
      messenger.showSnackBar(SnackBar(content: Text(t.contactFailed(supportNumber)), duration: const Duration(seconds: 6)));
    }
  }

  String _label(AppLocalizations t, String type) => switch (type) {
        'Question' => t.contactQuestion,
        'Problem' => t.contactProblem,
        'Suggestion' => t.contactSuggestion,
        _ => t.contactOther,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const text = TextStyle(color: Color(0xFF0F172A));
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(t.contactTitle, style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: tracking(context, 2), color: Color(0xFF0F172A))),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(t.contactIntro, style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF475569))),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _type,
              style: text,
              decoration: InputDecoration(labelText: t.contactType, filled: true, fillColor: Colors.white, border: const OutlineInputBorder()),
              items: [for (final x in _types) DropdownMenuItem(value: x, child: Text(_label(t, x)))],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _message,
              style: text,
              minLines: 4,
              maxLines: 8,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: t.contactMessage,
                hintText: t.contactHint,
                alignLabelWithHint: true,
                filled: true,
                fillColor: Colors.white,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final n = (v ?? '').trim().length;
                return n == 0 ? t.contactEmpty : (n < 10 ? t.contactShort : null);
              },
            ),
            const SizedBox(height: 8),
            Text(t.contactPreview, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
              child: Text('$supportNumber\n\n$_body', style: const TextStyle(fontSize: 13, height: 1.45, fontFamily: 'monospace', color: Color(0xFF334155))),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _send,
              icon: const Icon(Icons.sms),
              label: Text(t.contactSend.toUpperCase(), style: TextStyle(letterSpacing: tracking(context, 1.5), fontWeight: FontWeight.bold)),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            ),
            const SizedBox(height: 10),
            Text(t.contactNote, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }
}
