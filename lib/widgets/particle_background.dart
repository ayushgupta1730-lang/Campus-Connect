import 'package:flutter/material.dart';
import 'dart:math';

class ParticleBackground extends StatefulWidget {
  const ParticleBackground({super.key});

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with TickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        return CustomPaint(
          painter: ParticlePainter(controller.value),
          size: Size.infinite,
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class ParticlePainter extends CustomPainter {
  final double progress;

  ParticlePainter(this.progress);

  final Random random = Random();

  @override
  void paint(Canvas canvas, Size size) {
    drawStars(canvas, size);
    drawGlowBlobs(canvas, size);
  }

  void drawStars(Canvas canvas, Size size) {
    final starPaint = Paint()..color = Colors.white.withOpacity(0.6);

    for (int i = 0; i < 80; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = (random.nextDouble() * size.height + progress * 50) % size.height;

      canvas.drawCircle(
        Offset(dx, dy),
        random.nextDouble() * 1.5,
        starPaint,
      );
    }
  }

  void drawGlowBlobs(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = Colors.blueAccent.withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);

    for (int i = 0; i < 6; i++) {
      final dx = size.width * (i / 5) +
          sin(progress * 2 * pi + i) * 80;

      final dy = size.height *
          (0.2 + 0.6 * sin(progress * pi + i));

      canvas.drawCircle(
        Offset(dx, dy),
        120,
        glowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}