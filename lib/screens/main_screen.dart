import 'dart:ui';
import 'package:flutter/material.dart';
import '../main.dart'; // To access DashboardScreen
import '../widgets/app_drawer.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
                        minHeight:
                            constraints.maxHeight -
                            48, // Accounts for top/bottom padding
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.asset('assets/logo.jpg', height: 120),
                          SizedBox(height: constraints.maxHeight * 0.05),
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [
                                colorScheme.primary,
                                colorScheme.secondary,
                              ],
                            ).createShader(bounds),
                            child: const Text(
                              'JANAK ARORA',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4,
                                height: 1.2,
                                color: Color.fromARGB(255, 5, 64, 201),
                              ),
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.05),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                              child: Container(
                                padding: const EdgeInsets.all(32),
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(
                                    255,
                                    255,
                                    255,
                                    255,
                                  ),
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
                                child: const Text(
                                  'PHAROS is an advanced cybersecurity application designed to detect voice phishing and deepfakes via real-time microphone monitoring.\n\nIt utilizes a persistent background engine for continuous audio capture during active calls to package and analyze voice data securely.',
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.6,
                                    color: Color(0xFF475569),
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.08),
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
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const DashboardScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.dashboard_customize,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'OPEN DASHBOARD',
                                style: TextStyle(
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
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
          .withOpacity(0.5) // Light techy blue-grey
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
      ..color = const Color(0xFF94A3B8).withOpacity(0.8)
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
