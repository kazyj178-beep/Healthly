import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'auth_page.dart';

const Color accentGreen = Color(0xFF20E3C2);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _ecgController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
      lowerBound: 0.92,
      upperBound: 1.08,
    )..repeat(reverse: true);

    _ecgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _fadeIn = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeOut,
    );

    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
      );
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _ecgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF081C24),
              Color(0xFF0B2C3A),
              Color(0xFF12394A),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const Spacer(flex: 2),

            /// 🛡️ Medical Icon (cleaner than heart)
            FadeTransition(
              opacity: _fadeIn,
              child: ScaleTransition(
                scale: _pulseController,
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: accentGreen.withOpacity(0.45),
                        blurRadius: 40,
                        spreadRadius: 6,
                      )
                    ],
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    size: 80,
                    color: accentGreen,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// Title
            const Text(
              "HEALTHLY",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                letterSpacing: 3.5,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Secure access for doctors & caretakers",
              style: TextStyle(
                color: Colors.white.withOpacity(0.65),
                fontSize: 14.5,
                letterSpacing: 0.4,
              ),
            ),

            const SizedBox(height: 48),

            /// 📈 ECG Line (mint green, subtle)
            SizedBox(
              height: 110,
              width: double.infinity,
              child: CustomPaint(
                painter: ECGPainter(_ecgController),
              ),
            ),

            const Spacer(flex: 3),

            Text(
              "Health data handled with care, security, and integrity.",
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 26),
          ],
        ),
      ),
    );
  }
}

/// ---------------- ECG PAINTER ----------------
class ECGPainter extends CustomPainter {
  final Animation<double> animation;
  ECGPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accentGreen.withOpacity(0.95)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = accentGreen.withOpacity(0.18)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    final path = Path();
    final midY = size.height / 2;
    final width = size.width;

    /// ECG heartbeat pattern (normalized)
    final beat = [
      Offset(0, 0),
      Offset(10, 0),
      Offset(18, -22),
      Offset(26, 32),
      Offset(36, 0),
      Offset(70, 0),
    ];

    final sweep = animation.value * 80; // speed control
    double x = -sweep;

    path.moveTo(x, midY);

    while (x < width) {
      for (final point in beat) {
        path.lineTo(
          x + point.dx,
          midY + point.dy,
        );
      }
      x += 90; // spacing between heartbeats
    }

    /// Glow first
    canvas.drawPath(path, glowPaint);

    /// Main ECG
    canvas.drawPath(path, paint);

    /// Moving pulse dot
    canvas.drawCircle(
      Offset((animation.value * width) % width, midY),
      4,
      Paint()..color = accentGreen,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}



