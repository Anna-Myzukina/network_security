import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/liquid_glass_theme.dart';
import 'bokeh_stage_painter.dart';
import 'glass_overlay_painter.dart';
import 'glassmorphic_letters.dart';

/// Hero banner displaying translucent 3D glassmorphic letters over animated
/// multi-layered bokeh lights with interactive pointer parallax and tap pulse.
class GlassmorphicWordmarkBanner extends StatefulWidget {
  final String word;
  final String? subtitle;
  final double? height;
  final VoidCallback? onTap;

  const GlassmorphicWordmarkBanner({
    super.key,
    this.word = 'NetworkSecurity',
    this.subtitle,
    this.height,
    this.onTap,
  });

  @override
  State<GlassmorphicWordmarkBanner> createState() =>
      _GlassmorphicWordmarkBannerState();
}

class _GlassmorphicWordmarkBannerState extends State<GlassmorphicWordmarkBanner>
    with TickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(Offset.zero);
  final List<BokehOrb> _orbs = BokehOrb.generate();
  final List<MicroSparkle> _sparkles = MicroSparkle.generate();

  @override
  void dispose() {
    _clock.dispose();
    _pulse.dispose();
    _pointer.dispose();
    super.dispose();
  }

  void _handleTap() {
    _pulse.forward(from: 0);
    widget.onTap?.call();
  }

  void _updatePointer(Offset localPosition, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    _pointer.value = Offset(
      (((localPosition.dx / size.width) - 0.5) * 2.0).clamp(-1.0, 1.0),
      (((localPosition.dy / size.height) - 0.5) * 2.0).clamp(-1.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 480.0;
        final metrics = _BannerMetrics.forWidth(
          width,
          heightOverride: widget.height,
        );
        final size = Size(width, metrics.height);

        return MouseRegion(
          onHover: (e) => _updatePointer(e.localPosition, size),
          onExit: (_) => _pointer.value = Offset.zero,
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: _handleTap,
            child: Container(
              height: metrics.height,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(metrics.borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.52 : 0.22),
                    blurRadius: 28,
                    spreadRadius: -4,
                    offset: const Offset(0, 12),
                  ),
                  BoxShadow(
                    color: LiquidGlassTokens.cyanBio.withValues(alpha: 0.12),
                    blurRadius: 34,
                    spreadRadius: -8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(metrics.borderRadius),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: BokehStagePainter(
                        orbs: _orbs,
                        clock: _clock,
                        pulse: _pulse,
                        pointer: _pointer,
                      ),
                    ),
                    BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 0.6, sigmaY: 0.6),
                      child: const SizedBox.expand(),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: metrics.horizontalPadding,
                        vertical: metrics.verticalPadding,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: GlassmorphicLetters(
                                  text: widget.word,
                                  clock: _clock,
                                  pulse: _pulse,
                                ),
                              ),
                            ),
                          ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 4),
                            _BannerSubtitle(text: widget.subtitle!),
                          ],
                        ],
                      ),
                    ),
                    IgnorePointer(
                      child: CustomPaint(
                        painter: GlassOverlayPainter(
                          sparkles: _sparkles,
                          flares: StarburstFlare.defaults,
                          borderRadius: metrics.borderRadius,
                          clock: _clock,
                          pulse: _pulse,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BannerMetrics {
  final double height;
  final double borderRadius;
  final double horizontalPadding;
  final double verticalPadding;

  const _BannerMetrics({
    required this.height,
    required this.borderRadius,
    required this.horizontalPadding,
    required this.verticalPadding,
  });

  factory _BannerMetrics.forWidth(double width, {double? heightOverride}) {
    if (width < 460) {
      return _BannerMetrics(
        height: heightOverride ?? 96,
        borderRadius: 22,
        horizontalPadding: 14,
        verticalPadding: 10,
      );
    }
    if (width < 820) {
      return _BannerMetrics(
        height: heightOverride ?? 116,
        borderRadius: 26,
        horizontalPadding: 20,
        verticalPadding: 12,
      );
    }
    return _BannerMetrics(
      height: heightOverride ?? 136,
      borderRadius: 28,
      horizontalPadding: 28,
      verticalPadding: 14,
    );
  }
}

class _BannerSubtitle extends StatelessWidget {
  final String text;

  const _BannerSubtitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: LiquidGlassTokens.cyanBio,
              boxShadow: [
                BoxShadow(
                  color: LiquidGlassTokens.cyanBio.withValues(alpha: 0.8),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: LiquidGlassTokens.monoReadout(
              size: 10.5,
              weight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.78),
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
