import 'package:flutter/material.dart';
import 'package:network_security_client/network_security_client.dart';

import '../theme/liquid_glass_theme.dart';

/// Liquid Glass Bento card displaying live A2A v1.0 multi-agent pipeline state
/// (`SnifferTriageAgent` → `ThreatAnalysisAgent`) and human-in-the-loop
/// `TASK_STATE_AUTH_REQUIRED` quarantine approvals.
class A2aPipelineBentoCard extends StatelessWidget {
  final A2aPipelineResult? pipelineResult;
  final bool isRunning;
  final VoidCallback onRunPipeline;
  final void Function(String taskId, bool approve) onResolveAuthTask;

  const A2aPipelineBentoCard({
    super.key,
    required this.pipelineResult,
    required this.isRunning,
    required this.onRunPipeline,
    required this.onResolveAuthTask,
  });

  Color _stateColor(LiquidGlassPalette palette, String state) {
    switch (state) {
      case 'TASK_STATE_AUTH_REQUIRED':
        return palette.amberAlert;
      case 'TASK_STATE_COMPLETED':
        return palette.emeraldHealthy;
      case 'TASK_STATE_WORKING':
      case 'TASK_STATE_SUBMITTED':
        return palette.cyanBio;
      default:
        return palette.crimsonQuarantine;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    final tasks = pipelineResult?.tasks ?? const <A2aTask>[];
    final authTasks = tasks
        .where((t) => t.state == 'TASK_STATE_AUTH_REQUIRED')
        .toList();
    final accent = authTasks.isNotEmpty ? palette.amberAlert : palette.irisGlow;

    return LiquidGlassCard(
      accentColor: accent,
      isHighlighted: isRunning || authTasks.isNotEmpty,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isRunning
                      ? 'A2A v1.0 AGENTS RUNNING...'
                      : authTasks.isNotEmpty
                      ? 'A2A AUTH REQUIRED (${authTasks.length})'
                      : 'A2A v1.0 MULTI-AGENT SENTINEL',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LiquidGlassTokens.monoReadout(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: accent,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: isRunning ? null : onRunPipeline,
                style: FilledButton.styleFrom(
                  backgroundColor: accent.withValues(
                    alpha: palette.isDark ? 0.18 : 0.12,
                  ),
                  foregroundColor: accent,
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(
                    color: accent.withValues(
                      alpha: palette.isDark ? 0.45 : 0.35,
                    ),
                  ),
                ),
                icon: isRunning
                    ? SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: accent,
                        ),
                      )
                    : const Icon(Icons.play_arrow_rounded, size: 15),
                label: Text(
                  isRunning ? 'ANALYZING' : 'RUN AI TRIAGE',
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
            pipelineResult != null
                ? pipelineResult!.statusMessage
                : 'SnifferTriageAgent (gemini-4-hydrogen) → ThreatAnalysisAgent (gemini-4-carbon) ready to audit Wi-Fi & BLE nodes.',
            style: LiquidGlassTokens.sansLabel(
              size: 12,
              weight: FontWeight.w500,
              color: palette.textSecondary,
            ),
          ),
          if (tasks.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...tasks.take(5).map((task) {
              final stateColor = _stateColor(palette, task.state);
              final needsAuth = task.state == 'TASK_STATE_AUTH_REQUIRED';
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.innerWellBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: stateColor.withValues(
                      alpha: needsAuth ? 0.55 : 0.25,
                    ),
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
                            task.state.replaceFirst('TASK_STATE_', ''),
                            style: LiquidGlassTokens.monoReadout(
                              size: 9.5,
                              weight: FontWeight.w700,
                              color: stateColor,
                            ),
                          ),
                        ),
                        Text(
                          task.agentName,
                          style: LiquidGlassTokens.sansLabel(
                            size: 12,
                            weight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          task.modelUsed,
                          style: LiquidGlassTokens.monoReadout(
                            size: 10,
                            color: palette.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      task.summary,
                      style: LiquidGlassTokens.sansLabel(
                        size: 12,
                        weight: FontWeight.w500,
                        color: palette.textSecondary,
                      ),
                    ),
                    if (needsAuth) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () =>
                                onResolveAuthTask(task.taskId, true),
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.crimsonQuarantine
                                  .withValues(
                                    alpha: palette.isDark ? 0.22 : 0.12,
                                  ),
                              foregroundColor: palette.quarantineActionText,
                              visualDensity: VisualDensity.compact,
                              side: BorderSide(
                                color: palette.crimsonQuarantine.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.shield_rounded, size: 14),
                            label: Text(
                              'APPROVE QUARANTINE',
                              style: LiquidGlassTokens.monoReadout(
                                size: 10,
                                weight: FontWeight.w700,
                                color: palette.quarantineActionText,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                onResolveAuthTask(task.taskId, false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: palette.textSecondary,
                              visualDensity: VisualDensity.compact,
                              side: BorderSide(color: palette.pillBorder),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 14),
                            label: Text(
                              'DISMISS',
                              style: LiquidGlassTokens.monoReadout(
                                size: 10,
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
            }),
          ],
        ],
      ),
    );
  }
}
