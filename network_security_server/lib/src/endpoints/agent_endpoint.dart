import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../agents/a2a_orchestrator.dart';
import '../generated/protocol.dart';

/// Serverpod RPC endpoint exposing the A2A v1.0 multi-agent security pipeline
/// (`SnifferTriageAgent` → `ThreatAnalysisAgent`) and self-describing AgentCards.
class AgentEndpoint extends Endpoint {
  final A2aSecurityOrchestrator _orchestrator = A2aSecurityOrchestrator();

  /// Returns the self-describing A2A v1.0 `AgentCard` manifests for all
  /// specialist security agents.
  Future<List<A2aAgentCard>> getAgentCards(Session session) async {
    return A2aSecurityOrchestrator.getAgentCards();
  }

  /// Runs the full A2A v1.0 multi-agent pipeline (`SnifferTriageAgent` →
  /// `ThreatAnalysisAgent`) on the latest PostgreSQL `NetworkDevice` rows.
  Future<A2aPipelineResult> runSecurityPipeline(
    Session session, {
    String? mode,
  }) async {
    final userId = session.authenticated?.authUserId;
    return await _orchestrator.runPipeline(
      session: session,
      ownerUserId: userId,
      requestedMode: mode,
    );
  }

  /// Fetches recent A2A `Task` records persisted in PostgreSQL.
  Future<List<A2aTask>> getRecentTasks(
    Session session, {
    String? mode,
  }) async {
    final userId = session.authenticated?.authUserId;
    return await A2aTask.db.find(
      session,
      where: (t) => mode != null
          ? t.ownerUserId.equals(userId) & t.scanMode.equals(mode)
          : t.ownerUserId.equals(userId),
      orderBy: (t) => t.updatedAt.desc(),
      limit: 15,
    );
  }

  /// Resolves a paused `TASK_STATE_AUTH_REQUIRED` task after operator decision.
  Future<A2aPipelineResult> resolveAuthRequiredTask(
    Session session,
    String taskId,
    bool approveQuarantine,
  ) async {
    final userId = session.authenticated?.authUserId;
    return await _orchestrator.resolveAuthTask(
      session: session,
      ownerUserId: userId,
      taskId: taskId,
      approveQuarantine: approveQuarantine,
    );
  }
}
