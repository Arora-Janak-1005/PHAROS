import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'l10n/app_localizations.dart';
import 'language.dart';
import 'native/pharos_native.dart';
import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';
import 'session_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLang.load(); // the saved language, before the first frame
  runApp(const PharosApp());
}

/// Asks for what capture needs, then starts the always-on native service.
/// Android 14 only lets a microphone service start while the app is visible, so this runs at launch.
Future<void> ensureMonitoring() async {
  final r = await [Permission.microphone, Permission.notification].request();
  if (r[Permission.microphone]?.isGranted ?? false) {
    try {
      await PharosNative.start();
    } catch (e) {
      debugPrint('[PHAROS] service start failed: $e');
    }
  }
}

class PharosApp extends StatefulWidget {
  const PharosApp({super.key});

  @override
  State<PharosApp> createState() => _PharosAppState();
}

class _PharosAppState extends State<PharosApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => ensureMonitoring());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      SessionManager.saveExitTime();
    }
    if (state == AppLifecycleState.resumed) {
      // e.g. the user just granted the microphone in system settings: pick monitoring back up.
      Permission.microphone.isGranted.then((ok) {
        if (ok) PharosNative.start().catchError((_) {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLang.locale,
      builder: (context, locale, _) => _app(locale),
    );
  }

  Widget _app(Locale locale) {
    return MaterialApp(
      title: 'PHAROS',
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Clean, light background
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF003399), // Deep Pharos Blue
          secondary: Color(0xFF2563EB), // Bright Blue
          surface: Colors.white,
          onSurface: Color(0xFF1E293B),
        ),
        // apply() gives every style a colour: replacing the whole TextTheme left dialog titles and typed text without one (invisible on white)
        textTheme: ThemeData.light().textTheme.apply(bodyColor: const Color(0xFF334155), displayColor: const Color(0xFF0F172A)),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF0F172A)),
          titleTextStyle: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      home: FutureBuilder<bool>(
        future: SessionManager.restore(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final isValid = snapshot.data ?? false;
          return isValid ? const MainScreen() : const AuthScreen();
        },
      ),
    );
  }
}
