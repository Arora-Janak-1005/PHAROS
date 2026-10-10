import 'dart:ui';
import 'package:flutter/material.dart';
import '../tracking.dart';
import '../account_store.dart';
import '../l10n/app_localizations.dart';
import '../native/pharos_native.dart';
import '../validators.dart';
import '../session_manager.dart';
import 'main_screen.dart';

enum _Mode { login, signup, reset }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.simLoader = PharosNative.sims});

  /// Where the SIM numbers come from (a test passes its own).
  final Future<List<SimInfo>> Function() simLoader;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  _Mode _mode = _Mode.login;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  List<SimInfo> _sims = []; // only SIMs that report a number
  SimInfo? _sim;
  String? _simErr; // why no number can be offered: none | hidden | denied | blocked | other (worded in the user's language when shown)
  String _simErrDetail = '';
  bool _loading = true, _busy = false, _showPass = false;

  @override
  void initState() {
    super.initState();
    _loadSims();
  }

  Future<void> _loadSims() async {
    setState(() {
      _loading = true;
      _simErr = null;
    });
    List<SimInfo> sims = [];
    String? err;
    var detail = '';
    try {
      final all = await widget.simLoader();
      sims = all.where((s) => s.key.length >= 10).toList();
      if (all.isEmpty) {
        err = 'none';
      } else if (sims.isEmpty) {
        err = 'hidden';
      }
    } on SimError catch (e) {
      err = e.code;
      detail = e.detail;
    } catch (e) {
      err = 'other';
      detail = '$e';
    }
    if (!mounted) return;
    setState(() {
      _sims = sims;
      _simErr = err;
      _simErrDetail = detail;
      _loading = false;
    });
    if (sims.isNotEmpty) await _pick(sims.first);
  }

  String _simErrText(AppLocalizations t) => switch (_simErr) {
        'none' => t.authNoSim,
        'hidden' => t.authSimHidden,
        'denied' => t.authSimDenied,
        'blocked' => t.authSimBlocked,
        _ => t.authSimReadFail(_simErrDetail),
      };

  /// Chooses the SIM number. Log in if it already has an account on this phone, otherwise sign up.
  Future<void> _pick(SimInfo s) async {
    final has = await AccountStore.exists(s.key);
    if (!mounted) return;
    setState(() {
      _sim = s;
      _passwordController.clear();
      if (_mode != _Mode.reset) _mode = has ? _Mode.login : _Mode.signup;
    });
  }

  void _go(_Mode m) => setState(() {
        _mode = m;
        _formKey.currentState?.reset();
        _nameController.clear();
        _passwordController.clear();
      });

  void _message(String text, {bool ok = false}) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
        content: Text(text, style: ok ? const TextStyle(fontWeight: FontWeight.bold) : null),
        backgroundColor: ok ? Theme.of(context).colorScheme.primary : Colors.red.shade700,
        duration: Duration(seconds: ok ? 1 : 3)));

  Future<void> _submit() async {
    final t = AppLocalizations.of(context);
    final sim = _sim;
    if (_busy) return;
    if (sim == null) {
      _message(t.authPickSim);
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final key = sim.key, password = _passwordController.text;
    final has = await AccountStore.exists(key);
    String? error, name;
    switch (_mode) {
      case _Mode.login:
        if (!has) {
          error = t.authNoAccount;
        } else {
          name = await AccountStore.login(key, password);
          if (name == null) error = t.authWrongPass;
        }
      case _Mode.signup:
        if (has) {
          error = t.authExists;
        } else {
          name = _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
          await AccountStore.create(key, name, password);
        }
      case _Mode.reset:
        if (has) {
          await AccountStore.setPassword(key, password);
        } else {
          error = t.authNoAccount;
        }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      _message(error);
      return;
    }
    if (_mode == _Mode.reset) {
      _go(_Mode.login);
      _message(t.authPassChanged, ok: true);
      return;
    }
    await SessionManager.signIn(key, name!);
    if (!mounted) return;
    _message(_mode == _Mode.login ? t.authLoginOk : t.authSignupOk, ok: true);
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _deco(String label, IconData icon, ColorScheme colorScheme, {String? helper}) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF64748B)),
        helperText: helper,
        prefixIcon: Icon(icon, color: colorScheme.secondary),
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colorScheme.secondary, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
      );

  static const _fieldStyle = TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold);

  /// The mobile number is never typed: it is the number of a SIM that is in the phone (one SIM: shown; several: a dropdown).
  Widget _simField(ColorScheme colorScheme, AppLocalizations t) {
    final deco = _deco(t.authMobile, Icons.sim_card_outlined, colorScheme);
    if (_loading) {
      return InputDecorator(decoration: deco, child: Text(t.authReading, style: _fieldStyle));
    }
    if (_sims.isEmpty) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InputDecorator(
          decoration: deco.copyWith(errorText: _simErrText(t), errorMaxLines: 4),
          child: Text(t.authNoNumber, style: _fieldStyle),
        ),
        TextButton.icon(onPressed: _loadSims, icon: const Icon(Icons.refresh), label: Text(t.authRecheck)),
      ]);
    }
    final s = _sim;
    final helper = s == null ? null : (s.carrier.isEmpty ? t.authSimHelperPlain(s.slot) : t.authSimHelper(s.slot, s.carrier));
    if (_sims.length == 1) {
      return InputDecorator(
        decoration: _deco(t.authMobile, Icons.sim_card_outlined, colorScheme, helper: helper),
        child: Text(_sims.first.number, style: _fieldStyle),
      );
    }
    return DropdownButtonFormField<SimInfo>(
      initialValue: _sim,
      isExpanded: true,
      style: _fieldStyle,
      decoration: _deco(t.authMobileChoose, Icons.sim_card_outlined, colorScheme, helper: helper),
      items: [for (final x in _sims) DropdownMenuItem(value: x, child: Text(t.authSimItem(x.slot, x.number), overflow: TextOverflow.ellipsis))],
      onChanged: (x) {
        if (x != null) _pick(x);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final t = AppLocalizations.of(context);
    final signup = _mode == _Mode.signup, reset = _mode == _Mode.reset;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8F9FA),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    padding: const EdgeInsets.all(32.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 20,
                          spreadRadius: -5,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.asset('assets/logo.jpg', height: 120),
                          const SizedBox(height: 8),
                          Text(
                            reset
                                ? t.authSubtitleReset
                                : signup
                                    ? t.authSubtitleSignup
                                    : t.authSubtitleLogin,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF475569),
                              letterSpacing: tracking(context, 1.5),
                            ),
                          ),
                          const SizedBox(height: 48),
                          if (signup) ...[
                            TextFormField(
                              controller: _nameController,
                              keyboardType: TextInputType.name,
                              textCapitalization: TextCapitalization.words,
                              style: _fieldStyle,
                              decoration: _deco(t.authName, Icons.person_outline, colorScheme),
                              validator: (value) => nameError(t, value),
                            ),
                            const SizedBox(height: 24),
                          ],
                          _simField(colorScheme, t),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_showPass,
                            style: _fieldStyle,
                            decoration: _deco(reset ? t.authNewPassword : t.authPassword, Icons.lock_outline, colorScheme).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(_showPass ? Icons.visibility_off : Icons.visibility, color: const Color(0xFF64748B)),
                                tooltip: _showPass ? t.authHidePass : t.authShowPass,
                                onPressed: () => setState(() => _showPass = !_showPass),
                              ),
                            ),
                            validator: (value) => passwordError(t, value),
                          ),
                          const SizedBox(height: 32),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: colorScheme.secondary,
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.secondary.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _busy ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                reset
                                    ? t.authSetNew
                                    : signup
                                        ? t.authCreate
                                        : t.authSubmit,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: tracking(context, 2),
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () => _go(_mode == _Mode.login ? _Mode.signup : _Mode.login),
                            child: Text(
                              reset
                                  ? t.authBackToLogin
                                  : signup
                                      ? t.authToLogin
                                      : t.authToSignup,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colorScheme.secondary,
                              ),
                            ),
                          ),
                          if (_mode == _Mode.login)
                            TextButton(
                              onPressed: () => _go(_Mode.reset),
                              child: Text(t.authForgot, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
