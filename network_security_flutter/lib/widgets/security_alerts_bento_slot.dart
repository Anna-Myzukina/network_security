import 'package:flutter/material.dart';
import 'package:network_security_client/network_security_client.dart';

import '../theme/liquid_glass_theme.dart';

/// Expandable Bento slot at the top of the dashboard for live security alerts.
class SecurityAlertsBentoSlot extends StatelessWidget {
  final List<SecurityIncident> incidents;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final ValueChanged<int> onQuarantineDevice;
  final ValueChanged<int> onResolveIncident;

  const SecurityAlertsBentoSlot({
    super.key,
    required this.incidents,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onQuarantineDevice,
    required this.onResolveIncident,
  });

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    final activeIncidents = incidents.where((i) => !i.isResolved).toList();
    final hasCritical = activeIncidents.any((i) => i.severity == 'critical');
    final hasActive = activeIncidents.isNotEmpty;

    final accentColor = !hasActive
        ? palette.emeraldHealthy
        : hasCritical
        ? palette.crimsonQuarantine
        : palette.amberAlert;

    final headlineIncident = hasActive ? activeIncidents.first : null;

    return LiquidGlassCard(
      accentColor: accentColor,
      isHighlighted: hasActive,
      onTap: onToggleExpand,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutBack,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _PulsingAlertDot(color: accentColor, isActive: hasActive),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(
                          alpha: palette.isDark ? 0.18 : 0.13,
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: accentColor.withValues(
                            alpha: palette.isDark ? 0.48 : 0.38,
                          ),
                        ),
                      ),
                      child: Text(
                        hasActive
                            ? '${activeIncidents.length} LIVE ${activeIncidents.length == 1 ? 'ALERT' : 'ALERTS'}'
                            : 'SHIELD NOMINAL',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LiquidGlassTokens.monoReadout(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: accentColor,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: palette.pillBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: palette.pillBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isExpanded ? 'HIDE' : 'INSPECT',
                        style: LiquidGlassTokens.monoReadout(
                          size: 10,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 3),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              headlineIncident != null
                  ? '${headlineIncident.deviceName} • ${headlineIncident.title}'
                  : 'All 8 apartment nodes verified • Zero unmitigated anomalies',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: LiquidGlassTokens.sansLabel(
                size: 13,
                weight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
            if (isExpanded) ...[
              const SizedBox(height: 16),
              Divider(
                height: 1,
                color: palette.dividerColor,
              ),
              const SizedBox(height: 14),
              if (incidents.isEmpty)
                Text(
                  'No security incidents recorded yet. Swipe across the radar tile to scan the apartment.',
                  style: LiquidGlassTokens.sansLabel(
                    size: 13,
                    color: palette.textSecondary,
                  ),
                )
              else
                ...incidents.map(
                  (incident) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _IncidentRowCard(
                      incident: incident,
                      onQuarantine: () => onQuarantineDevice(incident.deviceId),
                      onResolve: () {
                        if (incident.id != null) {
                          onResolveIncident(incident.id!);
                        }
                      },
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IncidentRowCard extends StatelessWidget {
  final SecurityIncident incident;
  final VoidCallback onQuarantine;
  final VoidCallback onResolve;

  const _IncidentRowCard({
    required this.incident,
    required this.onQuarantine,
    required this.onResolve,
  });

  Color _severityColor(
    LiquidGlassPalette palette,
    String severity,
    bool resolved,
  ) {
    if (resolved) return palette.emeraldHealthy;
    switch (severity) {
      case 'critical':
        return palette.crimsonQuarantine;
      case 'warning':
        return palette.amberAlert;
      default:
        return palette.electricAzure;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    final color = _severityColor(
      palette,
      incident.severity,
      incident.isResolved,
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.innerWellBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: incident.isResolved ? 0.28 : 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: palette.isDark ? 0.16 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  incident.isResolved
                      ? 'MITIGATED'
                      : incident.severity.toUpperCase(),
                  style: LiquidGlassTokens.monoReadout(
                    size: 10,
                    weight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              Text(
                incident.deviceName,
                style: LiquidGlassTokens.sansLabel(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.pillBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  incident.ipAddress,
                  style: LiquidGlassTokens.monoReadout(
                    size: 11,
                    color: palette.cyanBio,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            incident.title,
            style: LiquidGlassTokens.sansLabel(
              size: 13,
              weight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            incident.summary,
            style: LiquidGlassTokens.sansLabel(
              size: 12,
              weight: FontWeight.w400,
              color: palette.textSecondary,
            ),
          ),
          if (!incident.isResolved) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onQuarantine,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.crimsonQuarantine.withValues(
                      alpha: palette.isDark ? 0.22 : 0.12,
                    ),
                    foregroundColor: palette.quarantineActionText,
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(
                      color: palette.crimsonQuarantine.withValues(
                        alpha: palette.isDark ? 0.50 : 0.40,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.shield_outlined, size: 15),
                  label: Text(
                    'QUARANTINE NODE',
                    style: LiquidGlassTokens.monoReadout(
                      size: 10.5,
                      color: palette.quarantineActionText,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onResolve,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.textSecondary,
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(
                      color: palette.pillBorder,
                    ),
                  ),
                  icon: const Icon(Icons.check_circle_outline, size: 15),
                  label: Text(
                    'ACKNOWLEDGE',
                    style: LiquidGlassTokens.monoReadout(
                      size: 10.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PulsingAlertDot extends StatefulWidget {
  final Color color;
  final bool isActive;

  const _PulsingAlertDot({
    required this.color,
    required this.isActive,
  });

  @override
  State<_PulsingAlertDot> createState() => _PulsingAlertDotState();
}

class _PulsingAlertDotState extends State<_PulsingAlertDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final scale = widget.isActive ? 1.0 + (_controller.value * 0.45) : 1.0;
        return SizedBox(
          width: 22,
          height: 22,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(
                      alpha: widget.isActive
                          ? 0.35 * (1 - _controller.value * 0.6)
                          : 0.2,
                    ),
                  ),
                ),
              ),
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.75),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
