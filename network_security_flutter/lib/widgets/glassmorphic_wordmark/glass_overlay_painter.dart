import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class MicroSparkle {
  final double x;
  final double y;
  final double radius;
  final double phase;
  final int speed;

  const MicroSparkle({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.speed,
  });

  static List<MicroSparkle> generate({int count = 44, int seed = 108}) {
    final rng = math.Random(seed);
    return List.generate(
      count,
      (_) => MicroSparkle(
        x: 0.07 + rng.nextDouble() * 0.86,
        y: 0.22 + rng.nextDouble() * 0.56,
        radius: 0.8 + rng.nextDouble() * 1.3,
        phase: rng.nextDouble() * math.pi * 2,
        speed: 3 + rng.nextInt(4),
      ),
    );
  }
}

class StarburstFlare {
  final double x;
  final double y;
  final double maxSize;
  final double phase;

  const StarburstFlare({
    required this.x,
    required this.y,
    required this.maxSize,
    required this.phase,
  });

  static const defaults = <StarburstFlare>[
    StarburstFlare(x: 0.14, y: 0.29, maxSize: 15, phase: 0.2),
    StarburstFlare(x: 0.29, y: 0.42, maxSize: 11, phase: 1.5),
    StarburstFlare(x: 0.46, y: 0.28, maxSize: 14, phase: 2.7),
    StarburstFlare(x: 0.63, y: 0.33, maxSize: 13, phase: 4.1),
    StarburstFlare(x: 0.78, y: 0.30, maxSize: 16, phase: 5.0),
    StarburstFlare(x: 0.88, y: 0.44, maxSize: 12, phase: 0.9),
  ];
}

class GlassOverlayPainter extends CustomPainter {
  final List<MicroSparkle> sparkles;
  final List<StarburstFlare> flares;
  final double borderRadius;
  final ValueListenable<double> clock;
  final ValueListenable<double> pulse;

  GlassOverlayPainter({
    required this.sparkles,
    required this.flares,
    required this.borderRadius,
    required this.clock,
    required this.pulse,
  }) : super(repaint: Listenable.merge([clock, pulse]));

  @override
  void paint(Canvas canvas, Size size) {
    final theta = clock.value * math.pi * 2;
    final pulseBoost = math.sin(pulse.value * math.pi);

    _paintSparkles(canvas, size, theta, pulseBoost);
    _paintStarbursts(canvas, size, theta, pulseBoost);
    _paintPillRim(canvas, size);
  }

  void _paintSparkles(
    Canvas canvas,
    Size size,
    double theta,
    double pulseBoost,
  ) {
    for (final s in sparkles) {
      final wave = 0.5 + 0.5 * math.sin(theta * s.speed + s.phase);
      final twinkle = wave * wave * wave;
      final alpha = (twinkle * 0.85 + pulseBoost * 0.2).clamp(0.0, 1.0);
      if (alpha < 0.08) continue;

      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.radius * (0.7 + 0.5 * twinkle),
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  void _paintStarbursts(
    Canvas canvas,
    Size size,
    double theta,
    double pulseBoost,
  ) {
    for (final f in flares) {
      final wave = 0.5 + 0.5 * math.sin(theta * 4 + f.phase);
      final intensity = (wave * wave + pulseBoost * 0.55).clamp(0.0, 1.0);
      if (intensity < 0.12) continue;

      final center = Offset(f.x * size.width, f.y * size.height);
      final arm = f.maxSize * (0.45 + 0.65 * intensity);

      canvas.drawCircle(
        center,
        arm * 0.45,
        Paint()
          ..color = const Color(0xFFBAE6FD).withValues(alpha: 0.32 * intensity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );

      final star = _buildStarPath(center, arm);
      canvas.drawPath(
        star,
        Paint()..color = Colors.white.withValues(alpha: 0.92 * intensity),
      );
    }
  }

  Path _buildStarPath(Offset center, double arm) {
    final pinch = arm * 0.08;
    return Path()
      ..moveTo(center.dx, center.dy - arm)
      ..quadraticBezierTo(
        center.dx + pinch,
        center.dy - pinch,
        center.dx + arm,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + pinch,
        center.dy + pinch,
        center.dx,
        center.dy + arm,
      )
      ..quadraticBezierTo(
        center.dx - pinch,
        center.dy + pinch,
        center.dx - arm,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - pinch,
        center.dy - pinch,
        center.dx,
        center.dy - arm,
      )
      ..close();
  }

  void _paintPillRim(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(borderRadius),
    );

    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.55),
            const Color(0xFF38BDF8).withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.10),
            const Color(0xFFFFB703).withValues(alpha: 0.26),
          ],
          stops: const [0.0, 0.35, 0.70, 1.0],
        ).createShader(rect),
    );

    final sweep = (clock.value * 4) % 1.0;
    final glintWidth = size.width * 0.32;
    final glintCenter = size.width * (0.15 + 0.70 * sweep);
    final glintRect = Rect.fromLTWH(
      glintCenter - glintWidth / 2,
      0.5,
      glintWidth,
      1.8,
    );

    canvas.drawRect(
      glintRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.78),
            const Color(0xFF00F5D4).withValues(alpha: 0.45),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(glintRect),
    );
  }

  @override
  bool shouldRepaint(covariant GlassOverlayPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.sparkles != sparkles ||
      oldDelegate.flares != flares;
}
