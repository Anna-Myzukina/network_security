import 'dart:math';

import 'package:flutter/material.dart';
import 'package:network_security_client/network_security_client.dart';

import '../theme/liquid_glass_theme.dart';

/// Interactive Apartment Radar Bento Tile.
/// Pulling or swiping across the radar surface triggers an apartment scan
/// and animates all device tiles into place with staggered spring physics.
class RadarBentoTile extends StatefulWidget {
  final List<NetworkDevice> devices;
  final bool isScanning;
  final double totalBandwidthMbps;
  final int quarantinedCount;
  final String subnetCidr;
  final String scanMode;
  final int scanDurationMs;
  final VoidCallback onTriggerScan;

  const RadarBentoTile({
    super.key,
    required this.devices,
    required this.isScanning,
    required this.totalBandwidthMbps,
    required this.quarantinedCount,
    required this.subnetCidr,
    required this.scanMode,
    required this.scanDurationMs,
    required this.onTriggerScan,
  });

  @override
  State<RadarBentoTile> createState() => _RadarBentoTileState();
}

class _RadarBentoTileState extends State<RadarBentoTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweepController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat();

  double _dragDistance = 0.0;
  Offset? _dragFocus;

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragFocus = details.localPosition;
      _dragDistance += details.delta.distance;
    });
    if (_dragDistance > 36 && !widget.isScanning) {
      _dragDistance = 0;
      widget.onTriggerScan();
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_dragDistance > 16 && !widget.isScanning) {
      widget.onTriggerScan();
    }
    setState(() {
      _dragDistance = 0;
      _dragFocus = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    final onlineCount = widget.devices.length;
    final activeColor = widget.isScanning
        ? palette.cyanBio
        : palette.electricAzure;

    return GestureDetector(
      onPanUpdate: _handlePanUpdate,
      onPanEnd: _handlePanEnd,
      child: LiquidGlassCard(
        accentColor: activeColor,
        isHighlighted: widget.isScanning,
        onTap: widget.onTriggerScan,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.cyanBio.withValues(
                        alpha: palette.isDark ? 0.14 : 0.11,
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: palette.cyanBio.withValues(
                          alpha: palette.isDark ? 0.45 : 0.35,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.isScanning
                              ? Icons.radar_rounded
                              : Icons.wifi_tethering_rounded,
                          size: 13,
                          color: palette.cyanBio,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            widget.isScanning
                                ? (widget.scanMode == 'live'
                                      ? 'SWEEPING WI-FI + BLE...'
                                      : 'SCANNING DEMO LAB...')
                                : (widget.scanMode == 'live'
                                      ? 'DUAL-BAND WI-FI + BLE'
                                      : 'DEMO LAB SONAR'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: LiquidGlassTokens.monoReadout(
                              size: 10,
                              weight: FontWeight.w700,
                              color: palette.cyanBio,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.subnetCidr,
                  style: LiquidGlassTokens.monoReadout(
                    size: 10.5,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 210,
              width: double.infinity,
              child: AnimatedBuilder(
                animation: _sweepController,
                builder: (context, _) {
                  final speedMultiplier = widget.isScanning ? 3.0 : 1.0;
                  final angle =
                      (_sweepController.value * 2 * pi * speedMultiplier) %
                      (2 * pi);
                  return CustomPaint(
                    painter: _ApartmentRadarPainter(
                      sweepAngle: angle,
                      devices: widget.devices,
                      isScanning: widget.isScanning,
                      dragFocus: _dragFocus,
                      palette: palette,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            // Dual-band radio legend (WI-FI vs BT / BLE)
            Row(
              children: [
                _RadioLegendBadge(
                  icon: Icons.wifi_rounded,
                  label:
                      'WI-FI (${widget.devices.where((d) => d.connectionType == 'wifi').length})',
                  color: palette.cyanBio,
                  isDark: palette.isDark,
                ),
                const SizedBox(width: 8),
                _RadioLegendBadge(
                  icon: Icons.bluetooth_rounded,
                  label:
                      'BT / BLE (${widget.devices.where((d) => d.connectionType != 'wifi').length})',
                  color: palette.irisGlow,
                  isDark: palette.isDark,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: palette.innerWellBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: palette.innerWellBorder,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _RadarMetricColumn(
                      label: 'THROUGHPUT',
                      value:
                          '${widget.totalBandwidthMbps.toStringAsFixed(1)} Mbps',
                      valueColor: palette.cyanBio,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: _RadarMetricColumn(
                      label: 'ACTIVE NODES',
                      value: widget.scanMode == 'live'
                          ? '$onlineCount LIVE'
                          : '$onlineCount / 8',
                      valueColor: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: _RadarMetricColumn(
                      label: 'ISOLATED',
                      value: '${widget.quarantinedCount} VLAN',
                      valueColor: widget.quarantinedCount > 0
                          ? palette.crimsonQuarantine
                          : palette.emeraldHealthy,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.swipe_rounded,
                  size: 15,
                  color: palette.cyanBio.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pull or swipe across radar to rescan apartment & cascade tiles',
                    style: LiquidGlassTokens.sansLabel(
                      size: 11.5,
                      weight: FontWeight.w500,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioLegendBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;

  const _RadioLegendBadge({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.42 : 0.32),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: LiquidGlassTokens.monoReadout(
              size: 9.5,
              weight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarMetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _RadarMetricColumn({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: LiquidGlassTokens.monoReadout(
            size: 9.5,
            color: palette.textMuted,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: LiquidGlassTokens.monoReadout(
            size: 12.5,
            weight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _ApartmentRadarPainter extends CustomPainter {
  final double sweepAngle;
  final List<NetworkDevice> devices;
  final bool isScanning;
  final Offset? dragFocus;
  final LiquidGlassPalette palette;

  _ApartmentRadarPainter({
    required this.sweepAngle,
    required this.devices,
    required this.isScanning,
    required this.dragFocus,
    required this.palette,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) * 0.46;

    // Outer glow aura
    final bgGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.cyanBio.withValues(
            alpha: isScanning
                ? (palette.isDark ? 0.24 : 0.16)
                : (palette.isDark ? 0.12 : 0.08),
          ),
          palette.electricAzure.withValues(alpha: 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 1.15));
    canvas.drawCircle(center, maxRadius * 1.15, bgGlow);

    // Concentric range rings (-35 dBm, -50 dBm, -65 dBm, -80 dBm)
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = palette.isDark
          ? Colors.white.withValues(alpha: 0.13)
          : const Color(0xFF0F172A).withValues(alpha: 0.12);

    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, maxRadius * (i / 4), ringPaint);
    }

    // Crosshairs
    final axisPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = palette.isDark
          ? Colors.white.withValues(alpha: 0.08)
          : const Color(0xFF0F172A).withValues(alpha: 0.08);
    canvas.drawLine(
      Offset(center.dx - maxRadius, center.dy),
      Offset(center.dx + maxRadius, center.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - maxRadius),
      Offset(center.dx, center.dy + maxRadius),
      axisPaint,
    );

    // Sweeping radar cone
    final sweepRect = Rect.fromCircle(center: center, radius: maxRadius);
    final conePaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * pi,
        transform: GradientRotation(sweepAngle - 1.1),
        colors: [
          Colors.transparent,
          palette.cyanBio.withValues(alpha: 0.04),
          palette.cyanBio.withValues(
            alpha: isScanning
                ? (palette.isDark ? 0.42 : 0.30)
                : (palette.isDark ? 0.24 : 0.18),
          ),
        ],
        stops: const [0.0, 0.72, 1.0],
      ).createShader(sweepRect);
    canvas.drawCircle(center, maxRadius, conePaint);

    // Leading radar beam line
    final beamEnd = Offset(
      center.dx + cos(sweepAngle) * maxRadius,
      center.dy + sin(sweepAngle) * maxRadius,
    );
    final beamPaint = Paint()
      ..strokeWidth = 1.8
      ..color = palette.cyanBio.withValues(alpha: 0.85);
    canvas.drawLine(center, beamEnd, beamPaint);

    // Plot each apartment device around the router core
    for (var i = 0; i < devices.length; i++) {
      final d = devices[i];
      final deviceAngle = (i * (2 * pi / max(1, devices.length))) + 0.35;
      final normalizedDistance = ((d.signalStrengthDbm.abs() - 30) / 48.0)
          .clamp(0.26, 0.88);
      final nodeRadius = maxRadius * normalizedDistance;
      final nodePos = Offset(
        center.dx + cos(deviceAngle) * nodeRadius,
        center.dy + sin(deviceAngle) * nodeRadius,
      );

      final isBtBle =
          d.connectionType == 'bluetooth' || d.connectionType == 'ble';
      final Color blipColor;
      if (d.isQuarantined) {
        blipColor = palette.crimsonQuarantine;
      } else if (d.threatScore >= 70) {
        blipColor = palette.amberAlert;
      } else if (isBtBle) {
        blipColor = palette.irisGlow;
      } else {
        blipColor = palette.cyanBio;
      }

      // Connection tether to router center
      final tetherPaint = Paint()
        ..strokeWidth = 0.9
        ..color = blipColor.withValues(alpha: d.isQuarantined ? 0.20 : 0.32);
      canvas.drawLine(center, nodePos, tetherPaint);

      // Blip halo
      canvas.drawCircle(
        nodePos,
        isScanning ? 9.5 : 7.0,
        Paint()..color = blipColor.withValues(alpha: 0.24),
      );

      if (isBtBle) {
        // Distinct diamond blip for Bluetooth / BLE nodes
        final diamond = Path()
          ..moveTo(nodePos.dx, nodePos.dy - 5.2)
          ..lineTo(nodePos.dx + 5.2, nodePos.dy)
          ..lineTo(nodePos.dx, nodePos.dy + 5.2)
          ..lineTo(nodePos.dx - 5.2, nodePos.dy)
          ..close();
        canvas.drawPath(diamond, Paint()..color = blipColor);
      } else {
        // Circular blip for Wi-Fi nodes
        canvas.drawCircle(
          nodePos,
          4.2,
          Paint()..color = blipColor,
        );
      }
    }

    // Router core hub
    canvas.drawCircle(
      center,
      7,
      Paint()..color = palette.isDark ? Colors.white : palette.textPrimary,
    );
    canvas.drawCircle(
      center,
      13,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = palette.cyanBio,
    );

    if (dragFocus != null) {
      canvas.drawCircle(
        dragFocus!,
        24,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = palette.cyanBio.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ApartmentRadarPainter oldDelegate) {
    return oldDelegate.sweepAngle != sweepAngle ||
        oldDelegate.isScanning != isScanning ||
        oldDelegate.devices != devices ||
        oldDelegate.dragFocus != dragFocus ||
        oldDelegate.palette.isDark != palette.isDark;
  }
}
