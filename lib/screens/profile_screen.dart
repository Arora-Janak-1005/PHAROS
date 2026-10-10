import 'package:flutter/material.dart';
import '../account_store.dart';
import '../tracking.dart';
import '../l10n/app_localizations.dart';
import '../user_session.dart';
import '../validators.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

  Future<void> _changeName() async {
    final t = AppLocalizations.of(context);
    final name = await showDialog<String>(context: context, builder: (_) => _NameDialog(UserSession.name));
    if (name == null || !mounted) return;
    if (await AccountStore.setName(UserSession.mobileNumber, name)) {
      UserSession.name = name; // the welcome screen and the drawer read it from here; a restart reads it from the account
      setState(() {});
      _say(t.profileNameChanged);
    }
  }

  Future<void> _changePassword() async {
    final t = AppLocalizations.of(context);
    final password = await showDialog<String>(context: context, builder: (_) => const _PasswordDialog());
    if (password == null || !mounted) return;
    if (await AccountStore.setPassword(UserSession.mobileNumber, password)) _say(t.profilePassChanged);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(t.profileTitle, style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: tracking(context, 2), color: const Color(0xFF0F172A))),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: Align(
        alignment: const Alignment(0, -0.4), // Shifts slightly towards upper half
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF2563EB), width: 3),
                ),
                child: const CircleAvatar(
                  radius: 60,
                  backgroundColor: Color(0xFF2563EB),
                  child: Icon(Icons.person, size: 60, color: Colors.white),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  UserSession.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                UserSession.mobileNumber.isEmpty ? t.profileNoNumber : UserSession.mobileNumber,
                style: TextStyle(fontSize: 18, color: const Color(0xFF475569), letterSpacing: tracking(context, 1.5)),
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(onPressed: _changeName, icon: const Icon(Icons.edit_outlined), label: Text(t.profileChangeName)),
              const SizedBox(height: 10),
              OutlinedButton.icon(onPressed: _changePassword, icon: const Icon(Icons.lock_reset), label: Text(t.profileChangePass)),
            ],
          ),
        ),
      ),
    );
  }
}

const _dark = TextStyle(color: Color(0xFF0F172A));

/// Pops with the new name (trimmed, spaces collapsed), or null if cancelled.
class _NameDialog extends StatefulWidget {
  const _NameDialog(this.initial);
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _form = GlobalKey<FormState>();
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.profileChangeName),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _c,
          autofocus: true,
          style: _dark,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: t.authName),
          validator: (v) => nameError(t, v),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) Navigator.pop(context, _c.text.trim().replaceAll(RegExp(r'\s+'), ' '));
          },
          child: Text(t.setSave),
        ),
      ],
    );
  }
}

/// Asks for the current password (checked against the account) and the new one. Pops with the new password, or null if cancelled.
class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  bool _show = false, _wrong = false, _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _busy) return;
    setState(() {
      _busy = true;
      _wrong = false;
    });
    final ok = await AccountStore.login(UserSession.mobileNumber, _current.text) != null;
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, _new.text);
    } else {
      setState(() {
        _busy = false;
        _wrong = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final eye = IconButton(
      icon: Icon(_show ? Icons.visibility_off : Icons.visibility),
      tooltip: _show ? t.authHidePass : t.authShowPass,
      onPressed: () => setState(() => _show = !_show),
    );
    return AlertDialog(
      title: Text(t.profileChangePass),
      content: Form(
        key: _form,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: _current,
            obscureText: !_show,
            autofocus: true,
            style: _dark,
            decoration: InputDecoration(labelText: t.profileCurrentPass, errorText: _wrong ? t.profileWrongCurrent : null, suffixIcon: eye),
            validator: (v) => (v == null || v.isEmpty) ? t.authPassRequired : null,
          ),
          TextFormField(
            controller: _new,
            obscureText: !_show,
            style: _dark,
            decoration: InputDecoration(labelText: t.authNewPassword),
            validator: (v) => passwordError(t, v),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: _busy ? null : _save, child: Text(t.setSave)),
      ],
    );
  }
}
