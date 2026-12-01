import 'package:serverpod/serverpod.dart';

import '../endpoints/network_endpoint.dart';
import '../generated/protocol.dart';
import 'a2a_protocol.dart';
import 'sniffer_triage_agent.dart';
import 'threat_analysis_agent.dart';

/// Orchestrates the A2A v1.0 multi-agent security pipeline:
/// `SnifferTriageAgent` (`gemini-4-hydrogen`) → `ThreatAnalysisAgent` (`gemini-4-carbon`),
/// persisting A2A `Task` lifecycles and human-in-the-loop quarantine approvals in PostgreSQL.
class A2aSecurityOrchestrator {
  final SnifferTriageAgent _triageAgent = SnifferTriageAgent();
  final ThreatAnalysisAgent _threatAgent = ThreatAnalysisAgent();

  static List<A2aAgentCard> getAgentCards() {
    return [
      SnifferTriageAgent.buildAgentCard(),
      ThreatAnalysisAgent.buildAgentCard(),
    ];
  }

  Future<A2aPipelineResult> runPipeline({
    required Session session,
    required UuidValue? ownerUserId,
    required String? requestedMode,
  }) async {
    final networkEndpoint = NetworkEndpoint();
    final initialSnapshot = await networkEndpoint.getDashboardStatus(
      session,
      mode: requestedMode,
    );
    final activeMode = initialSnapshot.scanMode;

    // 1. Stage 1: SnifferTriageAgent triages all PostgreSQL NetworkDevice rows
    final triage = await _triageAgent.triageDevices(
      session: session,
      ownerUserId: ownerUserId,
      scanMode: activeMode,
      devices: initialSnapshot.devices,
    );

    final allTasks = <A2aTask>[triage.task];
    final allArtifacts = <A2aArtifact>[triage.artifact];
    var usedGemini = triage.usedGemini;

    // 2. Stage 2: Delegate suspicious nodes to ThreatAnalysisAgent in parallel
    final deviceById = <int, NetworkDevice>{
      for (final d in initialSnapshot.devices)
        if (d.id != null) d.id!: d,
    };

    final suspiciousTargets = triage.suspiciousDeviceIds
        .map((id) => deviceById[id])
        .whereType<NetworkDevice>()
        .toList();

    if (suspiciousTargets.isNotEmpty) {
      final analyses = await Future.wait(
        suspiciousTargets.map(
          (device) => _threatAgent.analyzeSuspiciousDevice(
            session: session,
            ownerUserId: ownerUserId,
            parentTaskId: triage.task.taskId,
            scanMode: activeMode,
            device: device,
            triageReason:
                triage.reasonsByDeviceId[device.id] ??
                'Flagged by SnifferTriageAgent',
          ),
        ),
      );

      for (final result in analyses) {
        allTasks.add(result.task);
        allArtifacts.add(result.artifact);
        if (result.usedGemini) usedGemini = true;
      }
    }

    // 3. Reload refreshed snapshot (now containing any newly stored SecurityIncidents)
    final refreshedSnapshot = await networkEndpoint.getDashboardStatus(
      session,
      mode: activeMode,
    );

    final authCount = allTasks
        .where((t) => t.state == A2aTaskState.authRequired)
        .length;

    final statusMessage = authCount > 0
        ? 'A2A pipeline paused on $authCount ${authCount == 1 ? 'node' : 'nodes'} requiring operator quarantine approval.'
        : 'A2A pipeline completed: ${initialSnapshot.devices.length} nodes triaged, ${suspiciousTargets.length} deep-analyzed.';

    return A2aPipelineResult(
      agentCards: getAgentCards(),
      tasks: allTasks,
      artifacts: allArtifacts,
      snapshot: refreshedSnapshot,
      usedGemini: usedGemini,
      statusMessage: statusMessage,
    );
  }

  /// Resolves a paused `TASK_STATE_AUTH_REQUIRED` task after human confirmation.
  Future<A2aPipelineResult> resolveAuthTask({
    required Session session,
    required UuidValue? ownerUserId,
    required String taskId,
    required bool approveQuarantine,
  }) async {
    final existingTask = await A2aTask.db.findFirstRow(
      session,
      where: (t) => t.taskId.equals(taskId),
    );

    final networkEndpoint = NetworkEndpoint();
    String mode = existingTask?.scanMode ?? 'live';

    if (existingTask != null) {
      if (approveQuarantine && existingTask.targetDeviceId != null) {
        await networkEndpoint.toggleQuarantine(
          session,
          existingTask.targetDeviceId!,
          true,
        );
      }

      await A2aTask.db.updateRow(
        session,
        existingTask.copyWith(
          state: A2aTaskState.completed,
          requiresQuarantineApproval: false,
          summary: approveQuarantine
              ? 'Operator APPROVED quarantine for ${existingTask.targetDeviceName ?? 'device'}.'
              : 'Operator DECLINED quarantine for ${existingTask.targetDeviceName ?? 'device'} (marked safe).',
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }

    final recentTasks = await A2aTask.db.find(
      session,
      where: (t) => t.ownerUserId.equals(ownerUserId) & t.scanMode.equals(mode),
      orderBy: (t) => t.updatedAt.desc(),
      limit: 12,
    );
    final refreshedSnapshot = await networkEndpoint.getDashboardStatus(
      session,
      mode: mode,
    );

    return A2aPipelineResult(
      agentCards: getAgentCards(),
      tasks: recentTasks,
      artifacts: const [],
      snapshot: refreshedSnapshot,
      usedGemini: true,
      statusMessage: approveQuarantine
          ? 'Quarantine approved & persisted in PostgreSQL.'
          : 'Task dismissed by operator.',
    );
  }
}
