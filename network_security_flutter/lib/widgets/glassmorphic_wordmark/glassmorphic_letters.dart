import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Renders translucent 3D glassmorphic lettering with chromatic rim glow,
/// beveled highlight stroke, and a sweeping specular reflection.
class GlassmorphicLetters extends StatelessWidget {
  final String text;
  final ValueListenable<double> clock;
  final ValueListenable<double> pulse;

  const GlassmorphicLetters({
    super.key,
    required this.text,
    required this.clock,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.outfit(
      fontSize: 76,
      fontWeight: FontWeight.w500,
      letterSpacing: -1.4,
      height: 1.05,
    );

    return AnimatedBuilder(
      animation: Listenable.merge([clock, pulse]),
      builder: (context, _) {
        final warmShift = 0.5 + 0.5 * math.sin(clock.value * math.pi * 2);
        final pulseBoost = math.sin(pulse.value * math.pi);
        final shimmerPos = -0.4 + ((clock.value * 4) % 1.0) * 1.8;

        return Stack(
          alignment: Alignment.center,
          children: [
            _buildGlowLayer(baseStyle, warmShift, pulseBoost),
            _buildFrostedFillLayer(baseStyle),
            _buildOuterRimLayer(baseStyle),
            _buildTopBevelLayer(baseStyle),
            _buildShimmerSweepLayer(baseStyle, shimmerPos, pulseBoost),
          ],
        );
      },
    );
  }

  Widget _buildGlowLayer(
    TextStyle baseStyle,
    double warmShift,
    double pulseBoost,
  ) {
    final warmColor = Color.lerp(
      const Color(0xFFFFB703),
      const Color(0xFFFF4D6D),
      warmShift,
    )!;

    return _ShadedText(
      text: text,
      style: baseStyle.copyWith(
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.5
          ..color = Colors.white
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      ),
      gradient: LinearGradient(
        colors: [
          warmColor.withValues(alpha: 0.62 + pulseBoost * 0.25),
          const Color(0xFF7DD3FC).withValues(alpha: 0.45 + pulseBoost * 0.20),
          const Color(0xFF00F5D4).withValues(alpha: 0.52 + pulseBoost * 0.25),
          const Color(0xFF38BDF8).withValues(alpha: 0.60 + pulseBoost * 0.22),
        ],
      ),
    );
  }

  Widget _buildFrostedFillLayer(TextStyle baseStyle) {
    return _ShadedText(
      text: text,
      style: baseStyle.copyWith(color: Colors.white),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.44),
          const Color(0xFFE0F7FA).withValues(alpha: 0.14),
          const Color(0xFFBAE6FD).withValues(alpha: 0.20),
          Colors.white.withValues(alpha: 0.36),
        ],
        stops: const [0.0, 0.38, 0.72, 1.0],
      ),
    );
  }

  Widget _buildOuterRimLayer(TextStyle baseStyle) {
    return _ShadedText(
      text: text,
      style: baseStyle.copyWith(
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      ),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFFFF8E7).withValues(alpha: 0.92),
          const Color(0xFFBAE6FD).withValues(alpha: 0.84),
          Colors.white.withValues(alpha: 0.94),
          const Color(0xFF99F6E4).withValues(alpha: 0.88),
          const Color(0xFFE0F2FE).withValues(alpha: 0.92),
        ],
      ),
    );
  }

  Widget _buildTopBevelLayer(TextStyle baseStyle) {
    return Transform.translate(
      offset: const Offset(0, -1.2),
      child: _ShadedText(
        text: text,
        style: baseStyle.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.15
            ..strokeJoin = StrokeJoin.round
            ..color = Colors.white,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.95),
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.35),
          ],
          stops: const [0.0, 0.35, 0.68, 1.0],
        ),
      ),
    );
  }

  Widget _buildShimmerSweepLayer(
    TextStyle baseStyle,
    double shimmerPos,
    double pulseBoost,
  ) {
    return _ShadedText(
      text: text,
      style: baseStyle.copyWith(color: Colors.white),
      gradient: LinearGradient(
        begin: const Alignment(-1.2, -0.6),
        end: const Alignment(1.2, 0.6),
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.68 + pulseBoost * 0.25),
          const Color(0xFFE0F7FA).withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: [
          0.0,
          (shimmerPos - 0.14).clamp(0.0, 1.0),
          shimmerPos.clamp(0.0, 1.0),
          (shimmerPos + 0.06).clamp(0.0, 1.0),
          (shimmerPos + 0.16).clamp(0.0, 1.0),
          1.0,
        ],
      ),
    );
  }
}

class _ShadedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient gradient;

  const _ShadedText({
    required this.text,
    required this.style,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: gradient.createShader,
      child: Text(text, maxLines: 1, style: style),
    );
  }
}
