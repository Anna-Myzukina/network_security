import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Adaptive Light/Dark color palette for 2026 Liquid Glass Bento surfaces.
class LiquidGlassPalette {
  final bool isDark;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color modalSurface;
  final Color innerWellBg;
  final Color innerWellBorder;
  final Color pillBg;
  final Color pillBorder;
  final Color dividerColor;

  final Color cyanBio;
  final Color electricAzure;
  final Color irisGlow;
  final Color amberAlert;
  final Color crimsonQuarantine;
  final Color emeraldHealthy;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color quarantineNoteText;
  final Color warningNoteText;
  final Color quarantineActionText;

  const LiquidGlassPalette._({
    required this.isDark,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.modalSurface,
    required this.innerWellBg,
    required this.innerWellBorder,
    required this.pillBg,
    required this.pillBorder,
    required this.dividerColor,
    required this.cyanBio,
    required this.electricAzure,
    required this.irisGlow,
    required this.amberAlert,
    required this.crimsonQuarantine,
    required this.emeraldHealthy,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.quarantineNoteText,
    required this.warningNoteText,
    required this.quarantineActionText,
  });

  static const LiquidGlassPalette dark = LiquidGlassPalette._(
    isDark: true,
    bgTop: Color(0xFF050811),
    bgMid: Color(0xFF0A1124),
    bgBottom: Color(0xFF070C18),
    modalSurface: Color(0xFF0B132B),
    innerWellBg: Color(0x4D000000),
    innerWellBorder: Color(0x1AFFFFFF),
    pillBg: Color(0x14FFFFFF),
    pillBorder: Color(0x29FFFFFF),
    dividerColor: Color(0x1FFFFFFF),
    cyanBio: Color(0xFF00F5D4),
    electricAzure: Color(0xFF38BDF8),
    irisGlow: Color(0xFF818CF8),
    amberAlert: Color(0xFFFFB800),
    crimsonQuarantine: Color(0xFFFF2A5F),
    emeraldHealthy: Color(0xFF10B981),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
    quarantineNoteText: Color(0xFFFF85A1),
    warningNoteText: Color(0xFFFFD166),
    quarantineActionText: Color(0xFFFFB3C6),
  );

  static const LiquidGlassPalette light = LiquidGlassPalette._(
    isDark: false,
    bgTop: Color(0xFFF4F7FB),
    bgMid: Color(0xFFEAF0F8),
    bgBottom: Color(0xFFF8FAFC),
    modalSurface: Color(0xFFF8FAFC),
    innerWellBg: Color(0xCCEEF3F9),
    innerWellBorder: Color(0xB3CBD5E1),
    pillBg: Color(0xB8E2E8F0),
    pillBorder: Color(0xCC94A3B8),
    dividerColor: Color(0x290F172A),
    cyanBio: Color(0xFF0891B2),
    electricAzure: Color(0xFF0284C7),
    irisGlow: Color(0xFF4F46E5),
    amberAlert: Color(0xFFB45309),
    crimsonQuarantine: Color(0xFFE11D48),
    emeraldHealthy: Color(0xFF059669),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    quarantineNoteText: Color(0xFFBE123C),
    warningNoteText: Color(0xFFB45309),
    quarantineActionText: Color(0xFFBE123C),
  );

  static LiquidGlassPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

/// 2026 Liquid Glass color & typography tokens for the Home Network Monitor.
class LiquidGlassTokens {
  static const Color voidBgTop = Color(0xFF050811);
  static const Color voidBgBottom = Color(0xFF0A1124);
  static const Color pearlBgTop = Color(0xFFF4F7FB);
  static const Color pearlBgBottom = Color(0xFFEAF0F8);

  static const Color cyanBio = Color(0xFF00F5D4);
  static const Color cyanPearl = Color(0xFF0891B2);
  static const Color electricAzure = Color(0xFF38BDF8);
  static const Color irisGlow = Color(0xFF818CF8);
  static const Color amberAlert = Color(0xFFFFB800);
  static const Color crimsonQuarantine = Color(0xFFFF2A5F);
  static const Color emeraldHealthy = Color(0xFF10B981);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static LiquidGlassPalette paletteOf(BuildContext context) =>
      LiquidGlassPalette.of(context);

  static TextStyle displayTitle({
    double size = 24,
    FontWeight weight = FontWeight.w800,
    Color color = textPrimary,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: -0.7,
      height: 1.12,
    );
  }

  static TextStyle sansLabel({
    double size = 13,
    FontWeight weight = FontWeight.w600,
    Color color = textPrimary,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: 1.25,
    );
  }

  static TextStyle monoReadout({
    double size = 12,
    FontWeight weight = FontWeight.w600,
    Color color = textPrimary,
    double letterSpacing = 0.2,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: 1.25,
    );
  }
}

/// Reusable 2026 Liquid Glass Bento surface with optical translucency,
/// crisp specular top-edge highlight, and chromatic rim refraction.
/// Adapts smoothly between obsidian Dark Mode and pearl-white Light Mode.
class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final Color accentColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double blurSigma;
  final bool isHighlighted;
  final VoidCallback? onTap;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.accentColor = LiquidGlassTokens.cyanBio,
    this.borderRadius = 26,
    this.padding = const EdgeInsets.all(18),
    this.blurSigma = 24,
    this.isHighlighted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 28,
                  spreadRadius: -4,
                  offset: const Offset(0, 14),
                ),
                if (isHighlighted)
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.18),
                    blurRadius: 32,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  ),
              ]
            : [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                  blurRadius: 24,
                  spreadRadius: -4,
                  offset: const Offset(0, 10),
                ),
                if (isHighlighted)
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.14),
                    blurRadius: 26,
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                  ),
              ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: CustomPaint(
            foregroundPainter: _SpecularGlassBorderPainter(
              borderRadius: borderRadius,
              accentColor: accentColor,
              isHighlighted: isHighlighted,
              isDark: isDark,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                splashColor: accentColor.withValues(alpha: 0.12),
                highlightColor: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : accentColor.withValues(alpha: 0.04),
                child: Container(
                  padding: padding,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: isDark
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.13),
                              accentColor.withValues(
                                alpha: isHighlighted ? 0.12 : 0.05,
                              ),
                              const Color(0xFF0B132B).withValues(alpha: 0.62),
                            ],
                            stops: const [0.0, 0.42, 1.0],
                          )
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.88),
                              Color.lerp(
                                const Color(0xFFF8FAFC),
                                accentColor,
                                isHighlighted ? 0.09 : 0.03,
                              )!.withValues(alpha: 0.78),
                              const Color(0xFFF1F5F9).withValues(alpha: 0.72),
                            ],
                            stops: const [0.0, 0.48, 1.0],
                          ),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecularGlassBorderPainter extends CustomPainter {
  final double borderRadius;
  final Color accentColor;
  final bool isHighlighted;
  final bool isDark;

  _SpecularGlassBorderPainter({
    required this.borderRadius,
    required this.accentColor,
    required this.isHighlighted,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.6),
      Radius.circular(borderRadius),
    );

    final perimeterPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isHighlighted ? 1.4 : 1.15
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? [
                Colors.white.withValues(alpha: 0.52),
                accentColor.withValues(alpha: isHighlighted ? 0.46 : 0.22),
                Colors.white.withValues(alpha: 0.08),
              ]
            : [
                Colors.white.withValues(alpha: 0.96),
                accentColor.withValues(alpha: isHighlighted ? 0.45 : 0.22),
                const Color(0xFF94A3B8).withValues(alpha: 0.30),
              ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, perimeterPaint);

    // Crisp specular top-edge highlight glint
    final glintWidth = size.width * 0.68;
    final glintRect = Rect.fromLTWH(
      (size.width - glintWidth) / 2,
      0.5,
      glintWidth,
      1.8,
    );
    final glintPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: isDark ? 0.78 : 0.98),
          accentColor.withValues(alpha: isDark ? 0.65 : 0.38),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.35, 0.65, 1.0],
      ).createShader(glintRect);

    canvas.drawRect(glintRect, glintPaint);
  }

  @override
  bool shouldRepaint(covariant _SpecularGlassBorderPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor ||
        oldDelegate.isHighlighted != isHighlighted ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.isDark != isDark;
  }
}
