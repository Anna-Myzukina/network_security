import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'a2a_protocol.dart';

/// Output of `SnifferTriageAgent` containing the A2A Task, Artifact, and
/// lists of benign vs. suspicious device IDs for delegation.
class TriageOutput {
  final A2aTask task;
  final A2aArtifact artifact;
  final List<int> suspiciousDeviceIds;
  final List<int> benignDeviceIds;
  final Map<int, String> reasonsByDeviceId;
  final bool usedGemini;

  const TriageOutput({
    required this.task,
    required this.artifact,
    required this.suspiciousDeviceIds,
    required this.benignDeviceIds,
    required this.reasonsByDeviceId,
    required this.usedGemini,
  });
}

/// A2A v1.0 Specialist Agent #1: Fast Wi-Fi + BLE Triage Agent.
/// Uses `gemini-4-hydrogen` (with graceful fallback to `gemini-3.5-flash-lite`)
/// to triage the latest `NetworkDevice` rows from PostgreSQL and separate
/// benign household nodes from suspicious Wi-Fi/BLE devices.
class SnifferTriageAgent {
  static const String agentId = 'sniffer-triage-v1';
  static const String agentName = 'SnifferTriageAgent';
  static const String primaryModel = 'gemini-4-hydrogen';
  static const String fallbackModel = 'gemini-3.5-flash-lite';

  static A2aAgentCard buildAgentCard() {
    return A2aAgentCard(
      agentId: agentId,
      name: agentName,
      description:
          'Fast A2A v1.0 triage agent that inspects live Wi-Fi & BLE PostgreSQL device telemetry and filters benign household nodes from suspicious transmitters.',
      version: '1.0.0',
      protocolVersion: '1.0',
      modelName: '$primaryModel (fallback: $fallbackModel)',
      supportedInterfaces: [
        'serverpod-rpc://agent/runSecurityPipeline',
        'a2a/v1.0/task-delegation',
      ],
      capabilities: [
        'fastTelemetryTriage',
        'wifiAndBleFiltering',
        'structuredArtifacts',
      ],
      skills: [
        'benign-vs-suspicious-classification',
        'private-mac-recognition',
        'open-port-pre-screening',
      ],
    );
  }

  Future<TriageOutput> triageDevices({
    required Session session,
    required UuidValue? ownerUserId,
    required String scanMode,
    required List<NetworkDevice> devices,
  }) async {
    final now = DateTime.now().toUtc();
    final taskId = 'triage-${now.millisecondsSinceEpoch}-${devices.length}';

    // 1. Persist TASK_STATE_SUBMITTED
    var task = await A2aTask.db.insertRow(
      session,
      A2aTask(
        ownerUserId: ownerUserId,
        taskId: taskId,
        agentName: agentName,
        modelUsed: primaryModel,
        state: A2aTaskState.submitted,
        scanMode: scanMode,
        summary: 'Submitted ${devices.length} Wi-Fi/BLE nodes for fast triage.',
        artifactJson: '{}',
        requiresQuarantineApproval: false,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 2. Transition to TASK_STATE_WORKING
    task = await A2aTask.db.updateRow(
      session,
      task.copyWith(
        state: A2aTaskState.working,
        summary: 'Analyzing ${devices.length} nodes via $primaryModel...',
        updatedAt: DateTime.now().toUtc(),
      ),
    );

    final deviceSummaries = devices
        .map(
          (d) => {
            'id': d.id,
            'name': d.name,
            'type': d.deviceType,
            'radio': d.connectionType,
            'ipOrProximity': d.ipAddress,
            'mac': d.macAddress,
            'vendor': d.vendor,
            'rssiDbm': d.signalStrengthDbm,
            'latencyMs': d.latencyMs,
            'openPorts': d.openPortsSummary,
            'threatScore': d.threatScore,
            'isQuarantined': d.isQuarantined,
            'note': d.statusNote,
          },
        )
        .toList();

    const systemPrompt = '''
You are SnifferTriageAgent, an A2A v1.0 home network triage specialist.
Your job is to quickly separate BENIGN apartment devices from SUSPICIOUS Wi-Fi/BLE nodes that need deeper investigation by ThreatAnalysisAgent.

Real-world home rules:
- Typical home devices like generic unnamed iPhones, trusted Apple Watch / iPhone rotating Private Wi-Fi MACs, Apple Continuity BLE 0x004C, paired Magic Mouse/AirPods, local Mac host, and normal router gateway ports (53/80/443 on .1) are BENIGN unless they expose dangerous services.
- Flag as SUSPICIOUS: devices with exposed RTSP (554), Telnet (23), ADB (5555), unexpected SSH (22) or HTTP-Alt (8080) on non-host/non-gateway nodes, unknown close-range BLE transmitters (RSSI > -55 dBm), rapid BLE advertising bursts, or threatScore >= 40 (and not already quarantined).

Respond ONLY with strict JSON in this exact format:
{
  "triageSummary": "1-sentence overview",
  "suspicious": [{"deviceId": 1, "reason": "short reason"}],
  "benign": [{"deviceId": 2, "reason": "short reason"}]
}
''';

    final userPrompt =
        'Triage these ${devices.length} apartment devices (scanMode=$scanMode):\n${jsonEncode(deviceSummaries)}';

    final llmResult = await A2aGenkitRuntime.generateWithFallback(
      session: session,
      primaryModel: primaryModel,
      fallbackModel: fallbackModel,
      systemPrompt: systemPrompt,
      userPrompt: userPrompt,
    );

    final suspiciousIds = <int>[];
    final benignIds = <int>[];
    final reasons = <int, String>{};
    var summary = '';
    var modelUsed = 'deterministic-triage';
    var usedGemini = false;

    final validDeviceIds = devices.map((d) => d.id).whereType<int>().toSet();

    if (llmResult != null) {
      final parsed = A2aGenkitRuntime.extractJsonObject(llmResult.text);
      if (parsed != null) {
        usedGemini = llmResult.usedGemini;
        modelUsed = llmResult.modelUsed;
        summary =
            parsed['triageSummary']?.toString() ??
            'Triaged ${devices.length} nodes via $modelUsed.';

        final rawSuspicious = parsed['suspicious'];
        if (rawSuspicious is List) {
          for (final item in rawSuspicious) {
            if (item is Map<String, dynamic>) {
              final id = (item['deviceId'] as num?)?.toInt();
              if (id != null && validDeviceIds.contains(id)) {
                suspiciousIds.add(id);
                reasons[id] =
                    item['reason']?.toString() ?? 'Flagged by triage agent';
              }
            }
          }
        }

        final rawBenign = parsed['benign'];
        if (rawBenign is List) {
          for (final item in rawBenign) {
            if (item is Map<String, dynamic>) {
              final id = (item['deviceId'] as num?)?.toInt();
              if (id != null &&
                  validDeviceIds.contains(id) &&
                  !suspiciousIds.contains(id)) {
                benignIds.add(id);
                reasons[id] = item['reason']?.toString() ?? 'Benign home node';
              }
            }
          }
        }
      }
    }

    // Deterministic fallback / gap-filler for any unclassified devices
    for (final d in devices) {
      final id = d.id;
      if (id == null) continue;
      if (suspiciousIds.contains(id) || benignIds.contains(id)) continue;

      final isBenignPrivate =
          (d.name.toLowerCase().startsWith('iphone') ||
              d.name.toLowerCase().contains('apple watch') ||
              d.room == 'Local Host') &&
          d.threatScore < 50;

      if (!d.isQuarantined && !isBenignPrivate && d.threatScore >= 40) {
        suspiciousIds.add(id);
        reasons[id] =
            'Elevated risk (${d.threatScore}/100): ${d.openPortsSummary}';
      } else {
        benignIds.add(id);
        reasons[id] = 'Normal apartment node (${d.vendor})';
      }
    }

    if (summary.isEmpty) {
      summary =
          'Triaged ${devices.length} nodes: ${suspiciousIds.length} suspicious handed off to ThreatAnalysisAgent, ${benignIds.length} benign.';
    }

    final artifactPayload = {
      'agentId': agentId,
      'modelUsed': modelUsed,
      'scanMode': scanMode,
      'triageSummary': summary,
      'suspiciousDeviceIds': suspiciousIds,
      'benignDeviceIds': benignIds,
      'reasons': reasons.map((k, v) => MapEntry(k.toString(), v)),
    };
    final artifactJson = jsonEncode(artifactPayload);

    // 3. Transition to TASK_STATE_COMPLETED
    final completedAt = DateTime.now().toUtc();
    task = await A2aTask.db.updateRow(
      session,
      task.copyWith(
        modelUsed: modelUsed,
        state: A2aTaskState.completed,
        summary: summary,
        artifactJson: artifactJson,
        updatedAt: completedAt,
      ),
    );

    final artifact = A2aArtifact(
      artifactId: 'artifact-$taskId',
      name: 'sniffer-triage-report.json',
      mimeType: 'application/json',
      summary: summary,
      payloadJson: artifactJson,
      createdAt: completedAt,
    );

    return TriageOutput(
      task: task,
      artifact: artifact,
      suspiciousDeviceIds: suspiciousIds,
      benignDeviceIds: benignIds,
      reasonsByDeviceId: reasons,
      usedGemini: usedGemini,
    );
  }
}
