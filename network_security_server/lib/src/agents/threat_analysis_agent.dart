import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'a2a_protocol.dart';

/// Output of `ThreatAnalysisAgent` for a delegated suspicious device task.
class ThreatAnalysisOutput {
  final A2aTask task;
  final A2aArtifact artifact;
  final SecurityIncident? verifiedIncident;
  final bool usedGemini;

  const ThreatAnalysisOutput({
    required this.task,
    required this.artifact,
    required this.verifiedIncident,
    required this.usedGemini,
  });
}

/// A2A v1.0 Specialist Agent #2: Deep Threat Analysis Agent.
/// Uses `gemini-4-carbon` (with fallback to `gemini-3.5-flash-lite`) to evaluate
/// real-world home risks, distinguish anonymized/rotating Apple MACs from real
/// exposed-port or unknown-host threats, pause in `TASK_STATE_AUTH_REQUIRED`
/// when quarantine needs human confirmation, and persist verified `SecurityIncident`
/// records in PostgreSQL.
class ThreatAnalysisAgent {
  static const String agentId = 'threat-analysis-v1';
  static const String agentName = 'ThreatAnalysisAgent';
  static const String primaryModel = 'gemini-4-carbon';
  static const String fallbackModel = 'gemini-3.5-flash-lite';

  static A2aAgentCard buildAgentCard() {
    return A2aAgentCard(
      agentId: agentId,
      name: agentName,
      description:
          'Deep A2A v1.0 threat analyst using gemini-4-carbon that evaluates real-world apartment risks, requests human confirmation via TASK_STATE_AUTH_REQUIRED before quarantine, and stores verified SecurityIncidents.',
      version: '1.0.0',
      protocolVersion: '1.0',
      modelName: '$primaryModel (fallback: $fallbackModel)',
      supportedInterfaces: [
        'serverpod-rpc://agent/runSecurityPipeline',
        'serverpod-rpc://agent/resolveAuthRequiredTask',
        'a2a/v1.0/human-in-the-loop',
      ],
      capabilities: [
        'deepThreatReasoning',
        'humanInTheLoopAuth',
        'postgresIncidentPersistence',
        'structuredArtifacts',
      ],
      skills: [
        'false-positive-mac-randomization-filtering',
        'exposed-port-exploit-assessment',
        'ble-proximity-anomaly-verification',
      ],
    );
  }

  Future<ThreatAnalysisOutput> analyzeSuspiciousDevice({
    required Session session,
    required UuidValue? ownerUserId,
    required String parentTaskId,
    required String scanMode,
    required NetworkDevice device,
    required String triageReason,
  }) async {
    final now = DateTime.now().toUtc();
    final taskId = 'threat-${now.millisecondsSinceEpoch}-${device.id ?? 0}';

    // 1. Persist delegated TASK_STATE_SUBMITTED
    var task = await A2aTask.db.insertRow(
      session,
      A2aTask(
        ownerUserId: ownerUserId,
        taskId: taskId,
        parentTaskId: parentTaskId,
        agentName: agentName,
        modelUsed: primaryModel,
        state: A2aTaskState.submitted,
        scanMode: scanMode,
        targetDeviceId: device.id,
        targetDeviceName: device.name,
        summary: 'Delegated analysis for ${device.name} (${device.ipAddress}).',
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
        summary:
            'Evaluating threat posture of ${device.name} with $primaryModel...',
        updatedAt: DateTime.now().toUtc(),
      ),
    );

    const systemPrompt = '''
You are ThreatAnalysisAgent, a senior A2A v1.0 home network security analyst.
You receive a suspicious Wi-Fi or Bluetooth/BLE device delegated by SnifferTriageAgent.

Evaluate real-world apartment network risks accurately:
- Do NOT over-alert on benign privacy behaviors like generic unnamed iPhone hostnames or rotating Apple Watch / iPhone Private Wi-Fi MAC addresses when no risky ports are open.
- DO flag genuine threats: unencrypted RTSP (554), Telnet (23), ADB (5555), unexpected SSH (22) or HTTP-Alt (8080), unknown close-range BLE transmitters (RSSI > -55 dBm), or rapid BLE advertising bursts.
- Set "requiresQuarantine": true ONLY when isolating/quarantining the device is recommended and needs human operator approval (which pauses the A2A task in TASK_STATE_AUTH_REQUIRED).

Respond ONLY with strict JSON:
{
  "isRealThreat": true,
  "severity": "critical" | "warning" | "info",
  "title": "concise incident title",
  "summary": "clear 1-2 sentence explanation for a non-technical homeowner",
  "recommendedAction": "concrete action",
  "requiresQuarantine": true
}
''';

    final userPrompt = jsonEncode({
      'triageReason': triageReason,
      'device': {
        'id': device.id,
        'name': device.name,
        'type': device.deviceType,
        'radio': device.connectionType,
        'room': device.room,
        'ipOrProximity': device.ipAddress,
        'mac': device.macAddress,
        'vendor': device.vendor,
        'rssiDbm': device.signalStrengthDbm,
        'latencyMs': device.latencyMs,
        'openPorts': device.openPortsSummary,
        'threatScore': device.threatScore,
        'statusNote': device.statusNote,
      },
    });

    final llmResult = await A2aGenkitRuntime.generateWithFallback(
      session: session,
      primaryModel: primaryModel,
      fallbackModel: fallbackModel,
      systemPrompt: systemPrompt,
      userPrompt: userPrompt,
    );

    var isRealThreat = device.threatScore >= 55;
    var severity = device.threatScore >= 80
        ? 'critical'
        : device.threatScore >= 60
        ? 'warning'
        : 'info';
    var title = 'AI Verified Risk on ${device.name}';
    var summary =
        'Detected elevated risk (${device.threatScore}/100) on ${device.name}: ${device.openPortsSummary}.';
    var recommendedAction =
        'Review device activity or approve quarantine to isolate on Sandbox VLAN';
    var requiresQuarantine = device.threatScore >= 65;
    var modelUsed = 'deterministic-analyst';
    var usedGemini = false;

    if (llmResult != null) {
      final parsed = A2aGenkitRuntime.extractJsonObject(llmResult.text);
      if (parsed != null) {
        usedGemini = llmResult.usedGemini;
        modelUsed = llmResult.modelUsed;
        isRealThreat = parsed['isRealThreat'] == true;
        final rawSev = parsed['severity']?.toString().toLowerCase() ?? '';
        if (rawSev == 'critical' || rawSev == 'warning' || rawSev == 'info') {
          severity = rawSev;
        }
        title = parsed['title']?.toString().trim().isNotEmpty == true
            ? parsed['title'].toString().trim()
            : title;
        summary = parsed['summary']?.toString().trim().isNotEmpty == true
            ? parsed['summary'].toString().trim()
            : summary;
        recommendedAction =
            parsed['recommendedAction']?.toString().trim().isNotEmpty == true
            ? parsed['recommendedAction'].toString().trim()
            : recommendedAction;
        requiresQuarantine = parsed['requiresQuarantine'] == true;
      }
    }

    SecurityIncident? savedIncident;
    if (isRealThreat && device.id != null) {
      // Avoid duplicating an already-active AI incident for the same device
      final existing = await SecurityIncident.db.find(
        session,
        where: (t) =>
            t.ownerUserId.equals(ownerUserId) &
            t.scanMode.equals(scanMode) &
            t.deviceId.equals(device.id!) &
            t.isResolved.equals(false),
      );

      if (existing.isEmpty) {
        savedIncident = await SecurityIncident.db.insertRow(
          session,
          SecurityIncident(
            ownerUserId: ownerUserId,
            scanMode: scanMode,
            deviceId: device.id!,
            deviceName: device.name,
            ipAddress: device.ipAddress,
            severity: severity,
            title: title,
            summary: summary,
            recommendedAction: recommendedAction,
            isResolved: false,
            detectedAt: DateTime.now().toUtc(),
          ),
        );
      } else {
        savedIncident = await SecurityIncident.db.updateRow(
          session,
          existing.first.copyWith(
            severity: severity,
            title: title,
            summary: summary,
            recommendedAction: recommendedAction,
            detectedAt: DateTime.now().toUtc(),
          ),
        );
      }
    }

    // 3. Pause in TASK_STATE_AUTH_REQUIRED when quarantine needs human confirmation;
    // otherwise complete cleanly with TASK_STATE_COMPLETED.
    final finalState =
        (isRealThreat && requiresQuarantine && !device.isQuarantined)
        ? A2aTaskState.authRequired
        : A2aTaskState.completed;

    final artifactPayload = {
      'agentId': agentId,
      'modelUsed': modelUsed,
      'deviceId': device.id,
      'deviceName': device.name,
      'isRealThreat': isRealThreat,
      'severity': severity,
      'title': title,
      'summary': summary,
      'recommendedAction': recommendedAction,
      'requiresQuarantine': requiresQuarantine,
      'taskState': finalState,
      'incidentId': savedIncident?.id,
    };
    final artifactJson = jsonEncode(artifactPayload);
    final updatedAt = DateTime.now().toUtc();

    task = await A2aTask.db.updateRow(
      session,
      task.copyWith(
        modelUsed: modelUsed,
        state: finalState,
        summary: finalState == A2aTaskState.authRequired
            ? 'Awaiting operator approval to quarantine ${device.name}: $title'
            : (isRealThreat
                  ? 'Verified $severity risk on ${device.name}: $title'
                  : 'Cleared ${device.name} as benign home device.'),
        artifactJson: artifactJson,
        requiresQuarantineApproval: finalState == A2aTaskState.authRequired,
        updatedAt: updatedAt,
      ),
    );

    final artifact = A2aArtifact(
      artifactId: 'artifact-$taskId',
      name: 'threat-verdict-${device.deviceKey}.json',
      mimeType: 'application/json',
      summary: task.summary,
      payloadJson: artifactJson,
      createdAt: updatedAt,
    );

    return ThreatAnalysisOutput(
      task: task,
      artifact: artifact,
      verifiedIncident: savedIncident,
      usedGemini: usedGemini,
    );
  }
}
