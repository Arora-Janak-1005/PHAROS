import 'dart:ui';
import 'package:flutter/material.dart';
import '../tracking.dart';
import '../l10n/app_localizations.dart';
import '../protection.dart';
import '../advice.dart';
import '../protection_fixes.dart';
import '../user_session.dart';
import '../widgets/app_drawer.dart';
import '../widgets/protection_banner.dart';
import '../widgets/scam_followup.dart';
import 'dashboard_screen.dart';
import 'setup_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  Snapshot? _snap; // null until the first reading (the banner shows "checking")
  bool _busy = false;
  bool _hideScam = false; // the user closed the "what to do now" card

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh(); // e.g. back from the system settings page
  }

  Future<void> _refresh() async {
    try {
      final s = await Snapshot.read();
      if (mounted) setState(() => _snap = s);
    } catch (e) {
      debugPrint('[PHAROS] status check failed: $e');
    }
  }

  Future<void> _fix(Issue issue) async {
    setState(() => _busy = true);
    await fixIssue(context, issue);
    await _refresh();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _refresh(); // Preferences or the checklist may have changed what is true
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final t = AppLocalizations.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      drawer: const AppDrawer(),
      body: Container(
        decoration: const BoxDecoration(color: Colors.white),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: TechBackgroundPainter()),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 48, // Accounts for top/bottom padding
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.asset('assets/logo.jpg', height: 96),
                          SizedBox(height: constraints.maxHeight * 0.04),
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [
                                colorScheme.primary,
                                colorScheme.secondary,
                              ],
                            ).createShader(bounds),
                            child: Text(
                              UserSession.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: nameTracking(UserSession.name, 4),
                                height: 1.2,
                                color: Color.fromARGB(255, 5, 64, 201),
                              ),
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.03),
                          ProtectionBanner(
                            snap: _snap,
                            busy: _busy,
                            onFix: _fix,
                            onDetails: () => _open(const SetupScreen()),
                          ),
                          if (_snap?.scamTags != null && !_hideScam) ...[
                            SizedBox(height: constraints.maxHeight * 0.02),
                            ScamFollowUp(tags: parseTags(_snap!.scamTags), onClose: () => setState(() => _hideScam = true)),
                          ],
                          SizedBox(height: constraints.maxHeight * 0.03),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(255, 255, 255, 255),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: colorScheme.secondary.withValues(alpha: 0.5),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.secondary.withValues(alpha: 0.2),
                                      blurRadius: 20,
                                      spreadRadius: -5,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  '${t.homeIntro1}\n\n${t.homeIntro2}',
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    height: 1.5,
                                    color: Color(0xFF475569),
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.04),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: colorScheme.secondary,
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.secondary.withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () => _open(const DashboardScreen()),
                              icon: const Icon(
                                Icons.dashboard_customize,
                                color: Colors.white,
                              ),
                              label: Text(
                                t.homeOpenDashboard.toUpperCase(),
                                style: TextStyle(
                                  letterSpacing: tracking(context, 2),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _open(const SetupScreen()),
                            icon: Icon(Icons.checklist_rtl, color: colorScheme.secondary),
                            label: Text(
                              t.homeSetup(_snap?.done ?? 0, Snapshot.total).toUpperCase(),
                              style: TextStyle(letterSpacing: tracking(context, 1.5), fontWeight: FontWeight.bold, color: colorScheme.secondary),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide(color: colorScheme.secondary, width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TechBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
          .withValues(alpha: 0.5) // Light techy blue-grey
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw concentric circles top right
    final center1 = Offset(size.width * 0.85, size.height * 0.1);
    canvas.drawCircle(center1, 100, linePaint);
    canvas.drawCircle(center1, 150, linePaint);
    canvas.drawCircle(center1, 200, linePaint);
    canvas.drawCircle(center1, 250, linePaint);

    // Draw concentric circles bottom left
    final center2 = Offset(0, size.height * 0.9);
    canvas.drawCircle(center2, 80, linePaint);
    canvas.drawCircle(center2, 130, linePaint);
    canvas.drawCircle(center2, 180, linePaint);

    // Draw some tech circuit lines
    final path = Path();
    // Path 1
    path.moveTo(0, size.height * 0.7);
    path.lineTo(size.width * 0.3, size.height * 0.7);
    path.lineTo(size.width * 0.4, size.height * 0.6);
    path.lineTo(size.width, size.height * 0.6);

    // Path 2
    path.moveTo(0, size.height * 0.75);
    path.lineTo(size.width * 0.35, size.height * 0.75);
    path.lineTo(size.width * 0.45, size.height * 0.65);
    path.lineTo(size.width, size.height * 0.65);

    // Path 3 (Verticalish)
    path.moveTo(size.width * 0.15, 0);
    path.lineTo(size.width * 0.15, size.height * 0.2);
    path.lineTo(size.width * 0.25, size.height * 0.3);
    path.lineTo(size.width * 0.25, size.height * 0.5);

    canvas.drawPath(path, linePaint);

    // Draw connecting nodes (small circles)
    final nodePaint = Paint()
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    final nodes = [
      Offset(size.width * 0.3, size.height * 0.7),
      Offset(size.width * 0.4, size.height * 0.6),
      Offset(size.width * 0.35, size.height * 0.75),
      Offset(size.width * 0.45, size.height * 0.65),
      Offset(size.width * 0.15, size.height * 0.2),
      Offset(size.width * 0.25, size.height * 0.3),
      Offset(size.width * 0.25, size.height * 0.5),
    ];

    for (final node in nodes) {
      canvas.drawCircle(node, 4, nodePaint);
      canvas.drawCircle(node, 8, linePaint); // outer ring for node
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
