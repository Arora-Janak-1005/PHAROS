import 'l10n/app_localizations.dart';

/// A name is 2-30 characters (spaces around it are ignored).
String? nameError(AppLocalizations t, String? v) {
  final n = (v ?? '').trim();
  if (n.length < 2) return t.authNameRequired;
  if (n.length > 30) return t.authNameLong;
  return null;
}

/// A password is anything, 8 characters or longer (letters, digits, symbols and spaces are all fine).
String? passwordError(AppLocalizations t, String? v) {
  if (v == null || v.isEmpty) return t.authPassRequired;
  if (v.length < 8) return t.authPassShort;
  return null;
}
