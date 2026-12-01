import 'dart:async';

import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter/material.dart';
import 'package:json_schema_builder/json_schema_builder.dart'
    hide ValidationResult;

import '../theme/liquid_glass_theme.dart';

/// Locked A2UI v1.0 catalog ID for AetherGlass Home Network Sentinel.
const String sentinelA2uiCatalogId = 'https://aetherglass.local/sentinel/v1';

/// Builds the locked native Liquid Glass A2UI v1.0 catalog matching both
/// Light and Dark Bento themes:
/// - `SentinelStack` (root vertical layout container)
/// - `SentinelStatusBanner` (live A2A agent & model progress strip)
/// - `ThreatQuarantineCard` (human-in-the-loop quarantine confirmation card)
/// - `DeviceIdentityInsightCard` (Private-MAC / anonymized device insight card)
/// - `AllClearShieldCard` (all-clear emerald shield summary)
CatalogImplementation sentinelA2uiCatalog() {
  final sentinelStack = ComponentImplementation(
    name: 'SentinelStack',
    schema: Schema.object(
      properties: {
        'children': Schema.fromMap({
          r'$ref': r'common_types.json#/$defs/ChildList',
        }),
      },
      required: ['children'],
    ),
    builder: (context, node, props, buildChild) {
      final children = props.children('children');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            KeyedSubtree(
              key: NodeKey(children[i].instanceId),
              child: buildChild(children[i]),
            ),
            if (i < children.length - 1) const SizedBox(height: 10),
          ],
        ],
      );
    },
  );

  final sentinelStatusBanner = ComponentImplementation(
    name: 'SentinelStatusBanner',
    schema: Schema.object(
      properties: {
        'agentName': CommonSchemasV1.dynamicString,
        'modelName': CommonSchemasV1.dynamicString,
        'taskState': CommonSchemasV1.dynamicString,
        'message': CommonSchemasV1.dynamicString,
      },
      required: ['agentName', 'taskState', 'message'],
    ),
    builder: (context, node, props, buildChild) {
      final palette = LiquidGlassPalette.of(context);
      final agentName = props.string('agentName') ?? 'A2A Agent';
      final modelName = props.string('modelName') ?? 'gemini';
      final taskState = props.string('taskState') ?? 'TASK_STATE_WORKING';
      final message = props.string('message') ?? '';

      final Color stateColor;
      switch (taskState) {
        case 'TASK_STATE_AUTH_REQUIRED':
          stateColor = palette.amberAlert;
          break;
        case 'TASK_STATE_COMPLETED':
          stateColor = palette.emeraldHealthy;
          break;
        default:
          stateColor = palette.cyanBio;
      }

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.innerWellBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: stateColor.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: stateColor.withValues(
                      alpha: palette.isDark ? 0.18 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    taskState.replaceFirst('TASK_STATE_', ''),
                    style: LiquidGlassTokens.monoReadout(
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: stateColor,
                    ),
                  ),
                ),
                Text(
                  agentName,
                  style: LiquidGlassTokens.sansLabel(
                    size: 12,
                    weight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  modelName,
                  style: LiquidGlassTokens.monoReadout(
                    size: 10,
                    color: palette.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: LiquidGlassTokens.sansLabel(
                size: 12,
                weight: FontWeight.w500,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      );
    },
  );

  final threatQuarantineCard = ComponentImplementation(
    name: 'ThreatQuarantineCard',
    schema: Schema.object(
      properties: {
        'taskId': CommonSchemasV1.dynamicString,
        'deviceId': CommonSchemasV1.dynamicNumber,
        'deviceName': CommonSchemasV1.dynamicString,
        'ipAddress': CommonSchemasV1.dynamicString,
        'severity': CommonSchemasV1.dynamicString,
        'title': CommonSchemasV1.dynamicString,
        'summary': CommonSchemasV1.dynamicString,
        'recommendedAction': CommonSchemasV1.dynamicString,
        'modelUsed': CommonSchemasV1.dynamicString,
        'requiresAuth': CommonSchemasV1.dynamicBoolean,
        'confirmAction': Schema.fromMap({
          r'$ref': r'common_types.json#/$defs/Action',
        }),
        'dismissAction': Schema.fromMap({
          r'$ref': r'common_types.json#/$defs/Action',
        }),
      },
      required: ['deviceName', 'title', 'summary'],
    ),
    builder: (context, node, props, buildChild) {
      final palette = LiquidGlassPalette.of(context);
      final deviceName = props.string('deviceName') ?? 'Unknown Node';
      final ipAddress = props.string('ipAddress') ?? '';
      final severity = (props.string('severity') ?? 'warning').toLowerCase();
      final title = props.string('title') ?? 'Security Risk Detected';
      final summary = props.string('summary') ?? '';
      final recommendedAction = props.string('recommendedAction') ?? '';
      final modelUsed = props.string('modelUsed') ?? 'gemini-4-carbon';
      final requiresAuth = props.boolean('requiresAuth') ?? true;

      final accent = severity == 'critical'
          ? palette.crimsonQuarantine
          : palette.amberAlert;

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: palette.isDark ? 0.11 : 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: accent.withValues(alpha: palette.isDark ? 0.50 : 0.40),
            width: 1.2,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(
                      alpha: palette.isDark ? 0.22 : 0.14,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    requiresAuth
                        ? 'AUTH REQUIRED • ${severity.toUpperCase()}'
                        : severity.toUpperCase(),
                    style: LiquidGlassTokens.monoReadout(
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                Text(
                  deviceName,
                  style: LiquidGlassTokens.sansLabel(
                    size: 13.5,
                    weight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                if (ipAddress.isNotEmpty)
                  Text(
                    ipAddress,
                    style: LiquidGlassTokens.monoReadout(
                      size: 10.5,
                      color: palette.cyanBio,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: LiquidGlassTokens.sansLabel(
                size: 13,
                weight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              summary,
              style: LiquidGlassTokens.sansLabel(
                size: 12,
                weight: FontWeight.w400,
                color: palette.textSecondary,
              ),
            ),
            if (recommendedAction.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Recommended: $recommendedAction ($modelUsed)',
                style: LiquidGlassTokens.monoReadout(
                  size: 10,
                  color: palette.textMuted,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () {
                    unawaited(props.action('confirmAction')?.call());
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.crimsonQuarantine.withValues(
                      alpha: palette.isDark ? 0.24 : 0.14,
                    ),
                    foregroundColor: palette.quarantineActionText,
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(
                      color: palette.crimsonQuarantine.withValues(alpha: 0.50),
                    ),
                  ),
                  icon: const Icon(Icons.shield_rounded, size: 15),
                  label: Text(
                    'CONFIRM QUARANTINE',
                    style: LiquidGlassTokens.monoReadout(
                      size: 10,
                      weight: FontWeight.w700,
                      color: palette.quarantineActionText,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    unawaited(props.action('dismissAction')?.call());
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.textSecondary,
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(color: palette.pillBorder),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 15),
                  label: Text(
                    'MARK SAFE',
                    style: LiquidGlassTokens.monoReadout(
                      size: 10,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  final deviceIdentityInsightCard = ComponentImplementation(
    name: 'DeviceIdentityInsightCard',
    schema: Schema.object(
      properties: {
        'deviceName': CommonSchemasV1.dynamicString,
        'radioType': CommonSchemasV1.dynamicString,
        'address': CommonSchemasV1.dynamicString,
        'macAddress': CommonSchemasV1.dynamicString,
        'badgeLabel': CommonSchemasV1.dynamicString,
        'insightText': CommonSchemasV1.dynamicString,
      },
      required: ['deviceName', 'insightText'],
    ),
    builder: (context, node, props, buildChild) {
      final palette = LiquidGlassPalette.of(context);
      final deviceName = props.string('deviceName') ?? 'Home Node';
      final radioType = props.string('radioType') ?? 'WIFI';
      final address = props.string('address') ?? '';
      final macAddress = props.string('macAddress') ?? '';
      final badgeLabel = props.string('badgeLabel') ?? 'VERIFIED IDENTITY';
      final insightText = props.string('insightText') ?? '';

      final isBle = radioType == 'BLE' || radioType == 'BLUETOOTH';
      final accent = isBle ? palette.irisGlow : palette.cyanBio;

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.innerWellBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accent.withValues(alpha: 0.30),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(
                  isBle ? Icons.bluetooth_rounded : Icons.verified_user_rounded,
                  size: 14,
                  color: accent,
                ),
                Text(
                  deviceName,
                  style: LiquidGlassTokens.sansLabel(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(
                      alpha: palette.isDark ? 0.16 : 0.10,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badgeLabel,
                    style: LiquidGlassTokens.monoReadout(
                      size: 9,
                      weight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              insightText,
              style: LiquidGlassTokens.sansLabel(
                size: 11.5,
                weight: FontWeight.w400,
                color: palette.textSecondary,
              ),
            ),
            if (address.isNotEmpty || macAddress.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '$address • $macAddress',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LiquidGlassTokens.monoReadout(
                  size: 9.5,
                  color: palette.textMuted,
                ),
              ),
            ],
          ],
        ),
      );
    },
  );

  final allClearShieldCard = ComponentImplementation(
    name: 'AllClearShieldCard',
    schema: Schema.object(
      properties: {
        'headline': CommonSchemasV1.dynamicString,
        'summary': CommonSchemasV1.dynamicString,
        'verifiedCount': CommonSchemasV1.dynamicNumber,
        'modelUsed': CommonSchemasV1.dynamicString,
      },
      required: ['headline', 'summary'],
    ),
    builder: (context, node, props, buildChild) {
      final palette = LiquidGlassPalette.of(context);
      final headline = props.string('headline') ?? 'Mesh Shield Nominal';
      final summary = props.string('summary') ?? '';
      final verifiedCount = (props.number('verifiedCount') ?? 0).toInt();
      final modelUsed = props.string('modelUsed') ?? 'gemini';

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.emeraldHealthy.withValues(
            alpha: palette.isDark ? 0.14 : 0.10,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: palette.emeraldHealthy.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.verified_rounded,
              color: palette.emeraldHealthy,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headline,
                    style: LiquidGlassTokens.sansLabel(
                      size: 13.5,
                      weight: FontWeight.w700,
                      color: palette.emeraldHealthy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    summary,
                    style: LiquidGlassTokens.sansLabel(
                      size: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$verifiedCount NODES CLEARED • VERIFIED BY $modelUsed',
                    style: LiquidGlassTokens.monoReadout(
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: palette.emeraldHealthy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  return CatalogImplementation(
    id: sentinelA2uiCatalogId,
    protocolVersion: A2uiProtocolVersion.v1_0,
    components: [
      sentinelStack,
      sentinelStatusBanner,
      threatQuarantineCard,
      deviceIdentityInsightCard,
      allClearShieldCard,
    ],
  );
}
