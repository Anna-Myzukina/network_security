import 'package:flutter/material.dart';
import 'package:network_security_client/network_security_client.dart';

import '../theme/liquid_glass_theme.dart';

/// Individual Bento Grid tile for an apartment device.
/// Supports both tapping and horizontal swiping with spring physics
/// to quarantine or restore the device in PostgreSQL immediately.
class DeviceBentoTile extends StatefulWidget {
  final NetworkDevice device;
  final bool isHeroWide;
  final ValueChanged<bool> onToggleQuarantine;

  const DeviceBentoTile({
    super.key,
    required this.device,
    required this.onToggleQuarantine,
    this.isHeroWide = false,
  });

  @override
  State<DeviceBentoTile> createState() => _DeviceBentoTileState();
}

class _DeviceBentoTileState extends State<DeviceBentoTile> {
  double _dragOffsetX = 0.0;
  bool _isPressed = false;

  Color _accentForDevice(LiquidGlassPalette palette, NetworkDevice d) {
    if (d.isQuarantined) {
      return palette.crimsonQuarantine;
    }
    if (d.threatScore >= 70) {
      return palette.amberAlert;
    }
    if (d.connectionType == 'bluetooth' || d.connectionType == 'ble') {
      return palette.irisGlow;
    }
    if (d.threatScore >= 40) {
      return palette.electricAzure;
    }
    return palette.cyanBio;
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'watch':
        return Icons.watch_rounded;
      case 'iphone':
        return Icons.phone_iphone_rounded;
      case 'android_guest':
        return Icons.smartphone_rounded;
      case 'macbook':
        return Icons.laptop_mac_rounded;
      case 'camera':
        return Icons.videocam_rounded;
      case 'tv':
        return Icons.tv_rounded;
      case 'vacuum':
        return Icons.smart_toy_outlined;
      case 'bluetooth_audio':
        return Icons.headphones_rounded;
      case 'bluetooth_peripheral':
        return Icons.mouse_rounded;
      case 'ble_tracker':
        return Icons.bluetooth_searching_rounded;
      default:
        return Icons.router_rounded;
    }
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffsetX = (_dragOffsetX + details.delta.dx).clamp(-90.0, 90.0);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (_dragOffsetX.abs() > 42) {
      widget.onToggleQuarantine(!widget.device.isQuarantined);
    }
    setState(() {
      _dragOffsetX = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    final d = widget.device;
    final accent = _accentForDevice(palette, d);
    final isQuarantined = d.isQuarantined;
    final isHighRisk = !isQuarantined && d.threatScore >= 70;
    final isBtBle =
        d.connectionType == 'bluetooth' || d.connectionType == 'ble';
    final radioBadgeColor = isBtBle ? palette.irisGlow : palette.cyanBio;
    final radioBadgeLabel = d.connectionType == 'ble'
        ? 'BT / BLE'
        : d.connectionType == 'bluetooth'
        ? 'BT CLASSIC'
        : 'WI-FI';
    final proximityReadout = d.proximityMeters != null
        ? '~${d.proximityMeters!.toStringAsFixed(1)}m • ${d.connectionType == 'ble' ? 'BLE' : 'BT'}'
        : d.ipAddress;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalDragEnd,
      child: AnimatedScale(
        scale: _isPressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          transform: Matrix4.translationValues(_dragOffsetX, 0, 0),
          child: LiquidGlassCard(
            accentColor: accent,
            isHighlighted: isQuarantined || isHighRisk,
            onTap: () => widget.onToggleQuarantine(!isQuarantined),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top header: Device icon, room badge, and quarantine status toggle
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accent.withValues(
                              alpha: palette.isDark ? 0.28 : 0.16,
                            ),
                            accent.withValues(
                              alpha: palette.isDark ? 0.08 : 0.05,
                            ),
                          ],
                        ),
                        border: Border.all(
                          color: accent.withValues(
                            alpha: palette.isDark ? 0.55 : 0.35,
                          ),
                        ),
                      ),
                      child: Icon(
                        _iconForType(d.deviceType),
                        color: accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: LiquidGlassTokens.sansLabel(
                              size: widget.isHeroWide ? 16 : 14.5,
                              weight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: radioBadgeColor.withValues(
                                    alpha: palette.isDark ? 0.16 : 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: radioBadgeColor.withValues(
                                      alpha: palette.isDark ? 0.45 : 0.35,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isBtBle
                                          ? Icons.bluetooth_rounded
                                          : Icons.wifi_rounded,
                                      size: 10,
                                      color: radioBadgeColor,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      radioBadgeLabel,
                                      style: LiquidGlassTokens.monoReadout(
                                        size: 9,
                                        weight: FontWeight.w700,
                                        color: radioBadgeColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${d.room} • ${d.vendor}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: LiquidGlassTokens.sansLabel(
                                    size: 11,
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
                    const SizedBox(width: 8),
                    _StatusActionPill(
                      isQuarantined: isQuarantined,
                      isHighRisk: isHighRisk,
                      accentColor: accent,
                      isDark: palette.isDark,
                      onPressed: () =>
                          widget.onToggleQuarantine(!isQuarantined),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Technical monospaced readout strip (IP, MAC, Signal, Latency)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: palette.innerWellBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: palette.innerWellBorder,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: _MonoKeyValue(
                              label: isBtBle ? 'PROXIMITY' : 'IPv4',
                              value: isBtBle ? proximityReadout : d.ipAddress,
                              valueColor: isQuarantined
                                  ? palette.crimsonQuarantine
                                  : radioBadgeColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: _MonoKeyValue(
                              label: isBtBle ? 'RSSI' : 'BANDWIDTH',
                              value: isQuarantined
                                  ? (isBtBle
                                        ? 'SUPPRESSED'
                                        : '0.0 Mbps (LOCKED)')
                                  : (isBtBle
                                        ? '${d.signalStrengthDbm} dBm'
                                        : '${d.bandwidthMbps.toStringAsFixed(1)} Mbps'),
                              valueColor: isQuarantined
                                  ? palette.crimsonQuarantine
                                  : palette.textPrimary,
                              alignEnd: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: _MonoKeyValue(
                              label: 'MAC',
                              value: d.macAddress,
                              valueColor: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: _MonoKeyValue(
                              label: 'RF / PING',
                              value:
                                  '${d.signalStrengthDbm} dBm • ${isQuarantined ? "--" : "${d.latencyMs}ms"}',
                              valueColor: palette.textSecondary,
                              alignEnd: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Ports & threat score bar
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        d.openPortsSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LiquidGlassTokens.monoReadout(
                          size: 10.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(
                          alpha: palette.isDark ? 0.15 : 0.11,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'RISK ${d.threatScore}/100',
                        style: LiquidGlassTokens.monoReadout(
                          size: 10,
                          weight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  d.statusNote,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: LiquidGlassTokens.sansLabel(
                    size: 11.5,
                    weight: FontWeight.w500,
                    color: isQuarantined
                        ? palette.quarantineNoteText
                        : isHighRisk
                        ? palette.warningNoteText
                        : palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        isQuarantined
                            ? '← SWIPE OR TAP TO RESTORE NODE →'
                            : '← SWIPE OR TAP TO QUARANTINE →',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LiquidGlassTokens.monoReadout(
                          size: 9.5,
                          color: accent.withValues(alpha: 0.90),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      isQuarantined
                          ? Icons.lock_reset_rounded
                          : Icons.shield_moon_outlined,
                      size: 14,
                      color: accent.withValues(alpha: 0.90),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusActionPill extends StatelessWidget {
  final bool isQuarantined;
  final bool isHighRisk;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onPressed;

  const _StatusActionPill({
    required this.isQuarantined,
    required this.isHighRisk,
    required this.accentColor,
    required this.isDark,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final label = isQuarantined
        ? 'QUARANTINED'
        : isHighRisk
        ? 'ANOMALY'
        : 'ONLINE';

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: isDark ? 0.18 : 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: accentColor.withValues(alpha: isDark ? 0.55 : 0.38),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isQuarantined
                  ? Icons.lock_outline_rounded
                  : isHighRisk
                  ? Icons.warning_amber_rounded
                  : Icons.verified_user_outlined,
              size: 12,
              color: accentColor,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: LiquidGlassTokens.monoReadout(
                size: 10,
                weight: FontWeight.w700,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonoKeyValue extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool alignEnd;

  const _MonoKeyValue({
    required this.label,
    required this.value,
    required this.valueColor,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: LiquidGlassTokens.monoReadout(
            size: 9,
            color: palette.textMuted,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: LiquidGlassTokens.monoReadout(
            size: 11.5,
            weight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
