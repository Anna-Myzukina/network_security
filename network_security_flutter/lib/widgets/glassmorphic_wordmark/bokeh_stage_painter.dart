import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class BokehOrb {
  final double x;
  final double y;
  final double radius;
  final Color color;
  final int depth;
  final double phase;
  final double driftX;
  final double driftY;
  final int pulseSpeed;
  final double baseAlpha;

  const BokehOrb({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
    required this.depth,
    required this.phase,
    required this.driftX,
    required this.driftY,
    required this.pulseSpeed,
    required this.baseAlpha,
  });

  static List<BokehOrb> generate({int count = 38, int seed = 42}) {
    final rng = math.Random(seed);
    const colors = [
      Color(0xFFFF9F1C),
      Color(0xFFFFB703),
      Color(0xFFE63946),
      Color(0xFFD62828),
      Color(0xFF2A9D8F),
      Color(0xFF00F5D4),
      Color(0xFF38BDF8),
      Color(0xFF457B9D),
      Color(0xFFF4A261),
    ];

    return List.generate(count, (i) {
      final depth = i < 10 ? 0 : (i < 26 ? 1 : 2);
      final radius = switch (depth) {
        0 => 26.0 + rng.nextDouble() * 22.0,
        1 => 11.0 + rng.nextDouble() * 14.0,
        _ => 7.0 + rng.nextDouble() * 11.0,
      };
      final baseAlpha = switch (depth) {
        0 => 0.24 + rng.nextDouble() * 0.16,
        1 => 0.36 + rng.nextDouble() * 0.24,
        _ => 0.46 + rng.nextDouble() * 0.28,
      };

      return BokehOrb(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: radius,
        color: colors[rng.nextInt(colors.length)],
        depth: depth,
        phase: rng.nextDouble() * math.pi * 2,
        driftX: (rng.nextDouble() - 0.5) * (depth == 0 ? 0.08 : 0.14),
        driftY: (rng.nextDouble() - 0.5) * (depth == 0 ? 0.16 : 0.26),
        pulseSpeed: 1 + rng.nextInt(3),
        baseAlpha: baseAlpha,
      );
    });
  }
}

class BokehStagePainter extends CustomPainter {
  final List<BokehOrb> orbs;
  final ValueListenable<double> clock;
  final ValueListenable<double> pulse;
  final ValueListenable<Offset> pointer;

  BokehStagePainter({
    required this.orbs,
    required this.clock,
    required this.pulse,
    required this.pointer,
  }) : super(repaint: Listenable.merge([clock, pulse, pointer]));

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _paintBackdrop(canvas, rect);
    _paintOrbs(canvas, size);
    _paintVignette(canvas, rect);
  }

  void _paintBackdrop(Canvas canvas, Rect rect) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF1F090D),
          Color(0xFF0A070D),
          Color(0xFF11070A),
          Color(0xFF1D0A0C),
        ],
        stops: [0.0, 0.36, 0.72, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    _paintCornerGlow(
      canvas,
      Offset(rect.width * 0.14, rect.height * 0.25),
      rect.width * 0.34,
      const Color(0xFF8C1D24).withValues(alpha: 0.42),
    );
    _paintCornerGlow(
      canvas,
      Offset(rect.width * 0.86, rect.height * 0.20),
      rect.width * 0.30,
      const Color(0xFF9A3412).withValues(alpha: 0.36),
    );
    _paintCornerGlow(
      canvas,
      Offset(rect.width * 0.56, rect.height * 0.78),
      rect.width * 0.36,
      const Color(0xFF0F4C5C).withValues(alpha: 0.30),
    );
  }

  void _paintCornerGlow(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _paintOrbs(Canvas canvas, Size size) {
    final theta = clock.value * math.pi * 2;
    final pulseBoost = math.sin(pulse.value * math.pi);
    final offset = pointer.value;
    final sizeScale = (size.height / 132.0).clamp(0.65, 1.15);

    for (final orb in orbs) {
      final parallax = (orb.depth + 1) * 7.0;
      final cx =
          (orb.x +
                  math.sin(theta + orb.phase) * orb.driftX +
                  math.cos(theta * 2 + orb.phase) * 0.015) *
              size.width -
          offset.dx * parallax;
      final cy =
          (orb.y + math.cos(theta + orb.phase) * orb.driftY) * size.height -
          offset.dy * (parallax * 0.6);

      final wave = 0.74 + 0.26 * math.sin(theta * orb.pulseSpeed + orb.phase);
      final alpha = (orb.baseAlpha * wave + pulseBoost * 0.14).clamp(
        0.05,
        0.92,
      );
      final radius = orb.radius * sizeScale * (1.0 + pulseBoost * 0.08);
      final center = Offset(cx, cy);

      if (orb.depth == 0) {
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..color = orb.color.withValues(alpha: alpha)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        );
        continue;
      }

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              orb.color.withValues(alpha: alpha * 0.65),
              orb.color.withValues(alpha: alpha * 0.92),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            orb.depth == 1 ? 1.4 : 0.8,
          ),
      );

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = Color.lerp(
            orb.color,
            Colors.white,
            0.35,
          )!.withValues(alpha: alpha * 0.55),
      );
    }
  }

  void _paintVignette(Canvas canvas, Rect rect) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.36)],
          stops: const [0.55, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant BokehStagePainter oldDelegate) =>
      oldDelegate.orbs != orbs;
}
