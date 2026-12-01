import 'dart:async';
import 'dart:convert';

import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter/material.dart';

import '../a2ui/sentinel_a2ui_catalog.dart';
import '../client.dart';
import '../theme/liquid_glass_theme.dart';

/// Expandable `AI COPILOT` Bento slot that renders streamed A2UI v1.0 surfaces
/// from `client.network.streamAiCopilotSurface()` using the locked native
/// Liquid Glass catalog.
class AiCopilotBentoSlot extends StatefulWidget {
  final String scanMode;
  final bool isExpanded;
  final int triggerCounter;
  final VoidCallback onToggleExpand;
  final Future<void> Function(String taskId, bool approve) onResolveAuthTask;

  const AiCopilotBentoSlot({
    super.key,
    required this.scanMode,
    required this.isExpanded,
    required this.triggerCounter,
    required this.onToggleExpand,
    required this.onResolveAuthTask,
  });

  @override
  State<AiCopilotBentoSlot> createState() => _AiCopilotBentoSlotState();
}

class _AiCopilotBentoSlotState extends State<AiCopilotBentoSlot> {
  MessageProcessor<ComponentImplementation>? _processor;
  SurfaceModel<ComponentImplementation>? _surface;
  StreamSubscription<String>? _streamSub;
  bool _isStreaming = false;
  String? _streamError;
  String? _actionFeedback;

  @override
  void didUpdateWidget(covariant AiCopilotBentoSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCounter != oldWidget.triggerCounter &&
        widget.triggerCounter > 0) {
      _startA2uiCopilotStream();
    }
  }

  @override
  void dispose() {
    _streamSub?.cancel();
    _processor?.dispose();
    super.dispose();
  }

  void _initFreshProcessor() {
    _processor?.dispose();
    final nextProcessor = MessageProcessor<ComponentImplementation>(
      catalogs: [sentinelA2uiCatalog()],
    );

    nextProcessor.model.onSurfaceCreated.subscribe((created) {
      if (!mounted) return;
      setState(() {
        _surface = created;
      });
    });

    nextProcessor.model.onAction.subscribe((action) {
      unawaited(_handleSurfaceAction(action));
    });

    _processor = nextProcessor;
    _surface = null;
  }

  Future<void> _handleSurfaceAction(A2uiRendererAction action) async {
    final name = action.name;
    final ctx = action.context;
    final taskId = ctx['taskId']?.toString();
    final deviceName = ctx['deviceName']?.toString() ?? 'device';
    if (taskId == null || taskId.isEmpty) return;

    if (name == 'confirm_quarantine' || name == 'dismiss_quarantine') {
      final approve = name == 'confirm_quarantine';
      setState(() {
        _actionFeedback = approve
            ? 'Quarantining $deviceName in PostgreSQL...'
            : 'Marking $deviceName safe...';
      });
      await widget.onResolveAuthTask(taskId, approve);
      if (!mounted) return;
      setState(() {
        _actionFeedback = approve
            ? 'Operator confirmed quarantine for $deviceName.'
            : 'Operator marked $deviceName safe.';
      });
      // Re-stream updated A2UI surface reflecting the new PostgreSQL state
      await _startA2uiCopilotStream();
    }
  }

  Future<void> _startA2uiCopilotStream() async {
    await _streamSub?.cancel();
    _initFreshProcessor();

    setState(() {
      _isStreaming = true;
      _streamError = null;
      _actionFeedback = null;
    });

    try {
      final stream = client.network.streamAiCopilotSurface(
        mode: widget.scanMode,
      );
      _streamSub = stream.listen(
        (rawJson) {
          try {
            final decoded = jsonDecode(rawJson);
            _processor?.processMessages([decoded]);
          } catch (e) {
            if (!mounted) return;
            setState(() {
              _streamError = 'A2UI parse error: $e';
            });
          }
        },
        onError: (Object error) {
          if (!mounted) return;
          setState(() {
            _streamError = 'A2UI stream error: $error';
            _isStreaming = false;
          });
        },
        onDone: () {
          if (!mounted) return;
          setState(() {
            _isStreaming = false;
          });
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _streamError = 'Could not start AI Copilot stream: $e';
        _isStreaming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    final accent = palette.irisGlow;

    return LiquidGlassCard(
      accentColor: accent,
      isHighlighted: _isStreaming || _surface != null,
      onTap: widget.onToggleExpand,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutBack,
        alignment: Alignment.topCenter,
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
                    _isStreaming
                        ? 'AI COPILOT • STREAMING A2UI v1.0...'
                        : 'AI COPILOT • A2UI v1.0 PANEL',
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
                  onPressed: _isStreaming ? null : _startA2uiCopilotStream,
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
                  icon: _isStreaming
                      ? SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: accent,
                          ),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 14),
                  label: Text(
                    _isStreaming ? 'STREAMING' : 'AI COPILOT',
                    style: LiquidGlassTokens.monoReadout(
                      size: 10,
                      weight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            if (!widget.isExpanded && _surface == null) ...[
              const SizedBox(height: 8),
              Text(
                'Tap AI COPILOT to stream a tailored native control panel from SnifferTriageAgent & ThreatAnalysisAgent.',
                style: LiquidGlassTokens.sansLabel(
                  size: 12,
                  weight: FontWeight.w500,
                  color: palette.textSecondary,
                ),
              ),
            ],
            if (widget.isExpanded || _surface != null || _isStreaming) ...[
              const SizedBox(height: 12),
              if (_actionFeedback != null) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _actionFeedback!,
                    style: LiquidGlassTokens.monoReadout(
                      size: 10.5,
                      color: palette.emeraldHealthy,
                    ),
                  ),
                ),
              ],
              if (_streamError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _streamError!,
                    style: LiquidGlassTokens.sansLabel(
                      size: 12,
                      color: palette.crimsonQuarantine,
                    ),
                  ),
                ),
              if (_surface != null)
                A2uiSurface(
                  key: ObjectKey(_surface),
                  surface: _surface!,
                )
              else if (!_isStreaming)
                Text(
                  'Tap AI COPILOT to stream live A2UI v1.0 security cards directly from your Serverpod A2A agents.',
                  style: LiquidGlassTokens.sansLabel(
                    size: 12,
                    color: palette.textSecondary,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
