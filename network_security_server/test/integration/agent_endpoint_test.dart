import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given AgentEndpoint A2A v1.0 pipeline', (
    sessionBuilder,
    endpoints,
  ) {
    test(
      'when calling getAgentCards then SnifferTriageAgent and ThreatAnalysisAgent manifests are returned',
      () async {
        final cards = await endpoints.agent.getAgentCards(sessionBuilder);
        expect(cards.length, 2);
        expect(cards.any((c) => c.name == 'SnifferTriageAgent'), isTrue);
        expect(cards.any((c) => c.name == 'ThreatAnalysisAgent'), isTrue);
        for (final card in cards) {
          expect(card.protocolVersion, '1.0');
          expect(card.supportedInterfaces, isNotEmpty);
          expect(card.capabilities, isNotEmpty);
          expect(card.skills, isNotEmpty);
        }
      },
    );

    test(
      'when running security pipeline in demo mode then A2A tasks and artifacts are created and auth-required task can be approved',
      () async {
        final result = await endpoints.agent.runSecurityPipeline(
          sessionBuilder,
          mode: 'demo',
        );
        expect(result.agentCards.length, 2);
        expect(result.tasks, isNotEmpty);
        expect(result.artifacts, isNotEmpty);
        expect(result.snapshot.devices.length, 8);

        final authTasks = result.tasks
            .where((t) => t.state == 'TASK_STATE_AUTH_REQUIRED')
            .toList();
        expect(authTasks, isNotEmpty);

        final resolved = await endpoints.agent.resolveAuthRequiredTask(
          sessionBuilder,
          authTasks.first.taskId,
          true,
        );
        final updatedTask = resolved.tasks.firstWhere(
          (t) => t.taskId == authTasks.first.taskId,
        );
        expect(updatedTask.state, 'TASK_STATE_COMPLETED');
      },
    );
  });
}
