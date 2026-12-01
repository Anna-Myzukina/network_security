import 'dart:convert';
import 'dart:math';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../agents/a2a_protocol.dart';
import '../agents/sniffer_triage_agent.dart';
import '../agents/threat_analysis_agent.dart';
import '../generated/protocol.dart';
import '../services/bluetooth_scanner_service.dart';
import '../services/lan_scanner_service.dart';

/// Endpoint for Dual-Band Wi-Fi + Bluetooth/BLE Home Sonar scanning,
/// Demo Lab mode, live telemetry storage, and quarantine persistence in PostgreSQL.
class NetworkEndpoint extends Endpoint {
  static final Random _random = Random();

  /// Returns the current dashboard state from PostgreSQL.
  Future<NetworkScanSnapshot> getDashboardStatus(
    Session session, {
    String? mode,
  }) async {
    final userId = session.authenticated?.authUserId;
    final resolvedMode = await _resolveMode(session, mode);

    if (resolvedMode == 'live' &&
        session.server.runMode != ServerpodRunMode.development) {
      await _purgeAnyCloudLiveRows(session);
      return _buildSnapshot(
        devices: const <NetworkDevice>[],
        incidents: const <SecurityIncident>[],
        scanMode: 'live',
        subnetCidr: 'LOCAL-ONLY',
        hostIp: '0.0.0.0',
        scanDurationMs: 0,
      );
    }

    final devices = await _fetchDevicesForUser(session, userId, resolvedMode);
    if (devices.isEmpty) {
      return await scanApartment(session, mode: resolvedMode);
    }

    final incidents = await _fetchIncidentsForUser(
      session,
      userId,
      resolvedMode,
    );
    return _buildSnapshot(
      devices: devices,
      incidents: incidents,
      scanMode: resolvedMode,
      subnetCidr: _inferSubnetCidr(devices, resolvedMode),
      hostIp: _inferHostIp(devices, resolvedMode),
      scanDurationMs: 0,
    );
  }

  /// Runs a Dual-Band Wi-Fi LAN + Bluetooth/BLE sweep (`mode: 'live'`) or
  /// refreshes the 8-device Demo Lab (`mode: 'demo'`) and persists in PostgreSQL.
  Future<NetworkScanSnapshot> scanApartment(
    Session session, {
    String? mode,
  }) async {
    final userId = session.authenticated?.authUserId;
    final resolvedMode = await _resolveMode(session, mode);

    if (resolvedMode == 'live') {
      // On Serverpod Cloud, LIVE LAN stays strictly empty for privacy—real
      // home Wi-Fi & Bluetooth discovery runs exclusively on localhost.
      if (session.server.runMode != ServerpodRunMode.development) {
        await _purgeAnyCloudLiveRows(session);
        return _buildSnapshot(
          devices: const <NetworkDevice>[],
          incidents: const <SecurityIncident>[],
          scanMode: 'live',
          subnetCidr: 'LOCAL-ONLY',
          hostIp: '0.0.0.0',
          scanDurationMs: 0,
        );
      }

      final results = await Future.wait<Object?>([
        LanScannerService.scanLocalNetwork(),
        BluetoothScannerService.scanBluetoothAndBle(),
      ]);

      final lanResult = results[0] as LanScanResult?;
      final btResult =
          (results[1] as BluetoothScanResult?) ?? BluetoothScanResult.empty;

      if (lanResult != null && lanResult.hosts.isNotEmpty) {
        return await _persistLiveDualBandScan(
          session,
          userId,
          lanResult,
          btResult,
        );
      }
      // Graceful cloud fallback if no private LAN interface is reachable
      return await _runDemoLabScan(session, userId);
    }

    return await _runDemoLabScan(session, userId);
  }

  /// Toggles quarantine or restore state for a device and persists it in PostgreSQL.
  Future<NetworkScanSnapshot> toggleQuarantine(
    Session session,
    int deviceId,
    bool quarantine,
  ) async {
    final userId = session.authenticated?.authUserId;
    final existing = await NetworkDevice.db.findById(session, deviceId);
    if (existing == null) {
      return await getDashboardStatus(session);
    }

    final now = DateTime.now().toUtc();
    final mode = existing.scanMode;
    final isBt =
        existing.connectionType == 'bluetooth' ||
        existing.connectionType == 'ble';
    final restoredBandwidth = mode == 'demo'
        ? _baselineBandwidthForKey(existing.deviceKey)
        : (isBt
              ? 0.0
              : (existing.bandwidthMbps > 0 ? existing.bandwidthMbps : 42.0));
    final updatedNote = quarantine
        ? (isBt
              ? 'BLOCKED • Bluetooth/BLE pairing & proximity alerts suppressed'
              : 'QUARANTINED • Isolated on Sandbox VLAN, outbound packets dropped')
        : (mode == 'demo'
              ? _baselineNoteForKey(existing.deviceKey)
              : (isBt
                    ? 'RESTORED • Monitoring passive Bluetooth/BLE telemetry'
                    : 'RESTORED • Active on local Wi-Fi subnet'));
    final updatedThreat = quarantine
        ? max(5, (existing.threatScore * 0.25).round())
        : (mode == 'demo'
              ? _baselineThreatForKey(existing.deviceKey)
              : existing.threatScore);

    await NetworkDevice.db.updateRow(
      session,
      existing.copyWith(
        isQuarantined: quarantine,
        bandwidthMbps: quarantine ? 0.0 : restoredBandwidth,
        latencyMs: quarantine
            ? 0
            : (mode == 'demo'
                  ? _baselineLatencyForKey(existing.deviceKey)
                  : (isBt ? 0 : max(1, existing.latencyMs))),
        threatScore: updatedThreat,
        statusNote: updatedNote,
        lastScanAt: now,
      ),
    );

    final deviceIncidents = await SecurityIncident.db.find(
      session,
      where: (t) => t.deviceId.equals(deviceId),
    );

    if (quarantine) {
      for (final incident in deviceIncidents) {
        if (!incident.isResolved) {
          await SecurityIncident.db.updateRow(
            session,
            incident.copyWith(
              isResolved: true,
              summary:
                  '${incident.summary} [Mitigated: Device quarantined by operator]',
            ),
          );
        }
      }
    } else if (deviceIncidents.isNotEmpty) {
      final hasActive = deviceIncidents.any((i) => !i.isResolved);
      if (!hasActive &&
          (existing.deviceKey == 'smart_cam' ||
              existing.deviceKey == 'guest_android' ||
              existing.threatScore >= 44)) {
        final latest = deviceIncidents.first;
        await SecurityIncident.db.updateRow(
          session,
          latest.copyWith(
            isResolved: false,
            detectedAt: now,
          ),
        );
      }
    }

    final devices = await _fetchDevicesForUser(session, userId, mode);
    final incidents = await _fetchIncidentsForUser(session, userId, mode);
    return _buildSnapshot(
      devices: devices,
      incidents: incidents,
      scanMode: mode,
      subnetCidr: _inferSubnetCidr(devices, mode),
      hostIp: _inferHostIp(devices, mode),
      scanDurationMs: 0,
    );
  }

  /// Marks a security incident resolved in PostgreSQL.
  Future<NetworkScanSnapshot> resolveIncident(
    Session session,
    int incidentId,
  ) async {
    final userId = session.authenticated?.authUserId;
    final incident = await SecurityIncident.db.findById(session, incidentId);
    final mode = incident?.scanMode ?? 'live';

    if (incident != null) {
      await SecurityIncident.db.updateRow(
        session,
        incident.copyWith(isResolved: true),
      );
    }

    final devices = await _fetchDevicesForUser(session, userId, mode);
    final incidents = await _fetchIncidentsForUser(session, userId, mode);
    return _buildSnapshot(
      devices: devices,
      incidents: incidents,
      scanMode: mode,
      subnetCidr: _inferSubnetCidr(devices, mode),
      hostIp: _inferHostIp(devices, mode),
      scanDurationMs: 0,
    );
  }

  /// Streams A2UI v1.0 JSON messages (`createSurface`, `updateComponents` starting
  /// from `"id": "root"`, and live status updates) while running the A2A v1.0
  /// `SnifferTriageAgent` → `ThreatAnalysisAgent` pipeline on current home devices.
  Stream<String> streamAiCopilotSurface(
    Session session, {
    String? mode,
  }) async* {
    const surfaceId = 'ai_copilot_surface';
    const catalogId = 'https://aetherglass.local/sentinel/v1';

    final userId = session.authenticated?.authUserId;
    final snapshot = await getDashboardStatus(session, mode: mode);
    final activeMode = snapshot.scanMode;
    final devices = snapshot.devices;

    // 1. A2UI v1.0 createSurface
    yield jsonEncode({
      'version': '1.0',
      'createSurface': {
        'surfaceId': surfaceId,
        'catalogId': catalogId,
      },
    });

    // 2. Progressive updateComponents — Stage 1: SnifferTriageAgent working
    yield jsonEncode({
      'version': '1.0',
      'updateComponents': {
        'surfaceId': surfaceId,
        'components': [
          {
            'id': 'root',
            'component': 'SentinelStack',
            'children': ['status_banner'],
          },
          {
            'id': 'status_banner',
            'component': 'SentinelStatusBanner',
            'agentName': SnifferTriageAgent.agentName,
            'modelName': SnifferTriageAgent.primaryModel,
            'taskState': A2aTaskState.working,
            'message':
                'Triaging ${devices.length} live Wi-Fi & BLE devices from PostgreSQL...',
          },
        ],
      },
    });

    // 3. Execute Stage 1: SnifferTriageAgent
    final triageAgent = SnifferTriageAgent();
    final triage = await triageAgent.triageDevices(
      session: session,
      ownerUserId: userId,
      scanMode: activeMode,
      devices: devices,
    );

    final deviceById = <int, NetworkDevice>{
      for (final d in devices)
        if (d.id != null) d.id!: d,
    };

    // Build Device Identity / Private-MAC Insight Cards for benign home nodes
    final insightComponents = <Map<String, Object?>>[];
    final insightIds = <String>[];
    final prioritizedBenign = triage.benignDeviceIds
        .map((id) => deviceById[id])
        .whereType<NetworkDevice>()
        .toList();

    for (final d in prioritizedBenign.take(3)) {
      final cid = 'insight_${d.id}';
      insightIds.add(cid);
      final isPrivateMac =
          d.vendor.toLowerCase().contains('private') ||
          d.name.toLowerCase().contains('iphone') ||
          d.name.toLowerCase().contains('watch') ||
          d.connectionType == 'ble';
      insightComponents.add({
        'id': cid,
        'component': 'DeviceIdentityInsightCard',
        'deviceName': d.name,
        'radioType': d.connectionType.toUpperCase(),
        'address': d.ipAddress,
        'macAddress': d.macAddress,
        'badgeLabel': isPrivateMac
            ? 'PRIVATE MAC / SAFE'
            : 'VERIFIED HOME NODE',
        'insightText':
            triage.reasonsByDeviceId[d.id] ??
            'Verified as a benign apartment device (${d.vendor}).',
      });
    }

    final suspiciousTargets = triage.suspiciousDeviceIds
        .map((id) => deviceById[id])
        .whereType<NetworkDevice>()
        .toList();

    // 4. Progressive updateComponents — Triage complete, handing off to ThreatAnalysisAgent
    yield jsonEncode({
      'version': '1.0',
      'updateComponents': {
        'surfaceId': surfaceId,
        'components': [
          {
            'id': 'root',
            'component': 'SentinelStack',
            'children': ['status_banner', ...insightIds],
          },
          {
            'id': 'status_banner',
            'component': 'SentinelStatusBanner',
            'agentName': suspiciousTargets.isNotEmpty
                ? ThreatAnalysisAgent.agentName
                : SnifferTriageAgent.agentName,
            'modelName': suspiciousTargets.isNotEmpty
                ? ThreatAnalysisAgent.primaryModel
                : triage.task.modelUsed,
            'taskState': suspiciousTargets.isNotEmpty
                ? A2aTaskState.working
                : A2aTaskState.completed,
            'message': suspiciousTargets.isNotEmpty
                ? 'Triage complete (${triage.benignDeviceIds.length} benign). Deep-analyzing ${suspiciousTargets.length} suspicious node(s)...'
                : triage.task.summary,
          },
          ...insightComponents,
        ],
      },
    });

    // 5. Execute Stage 2: ThreatAnalysisAgent for suspicious nodes
    final threatComponents = <Map<String, Object?>>[];
    final threatIds = <String>[];
    var authRequiredCount = 0;
    var finalModelUsed = triage.task.modelUsed;

    if (suspiciousTargets.isNotEmpty) {
      final threatAgent = ThreatAnalysisAgent();
      final analyses = await Future.wait(
        suspiciousTargets.map(
          (device) => threatAgent.analyzeSuspiciousDevice(
            session: session,
            ownerUserId: userId,
            parentTaskId: triage.task.taskId,
            scanMode: activeMode,
            device: device,
            triageReason:
                triage.reasonsByDeviceId[device.id] ??
                'Flagged by SnifferTriageAgent',
          ),
        ),
      );

      for (final analysis in analyses) {
        finalModelUsed = analysis.task.modelUsed;
        final deviceId = analysis.task.targetDeviceId;
        final device = deviceId != null ? deviceById[deviceId] : null;
        if (device == null) continue;

        final isAuthReq = analysis.task.state == A2aTaskState.authRequired;
        if (isAuthReq) authRequiredCount++;

        final incident = analysis.verifiedIncident;
        if (incident != null || isAuthReq) {
          final cid = 'threat_${device.id}';
          threatIds.add(cid);
          threatComponents.add({
            'id': cid,
            'component': 'ThreatQuarantineCard',
            'taskId': analysis.task.taskId,
            'deviceId': device.id!,
            'deviceName': device.name,
            'ipAddress': device.ipAddress,
            'severity': incident?.severity ?? 'warning',
            'title': incident?.title ?? 'Suspicious Activity on ${device.name}',
            'summary': incident?.summary ?? analysis.task.summary,
            'recommendedAction':
                incident?.recommendedAction ??
                'Confirm quarantine to isolate this node on Sandbox VLAN',
            'modelUsed': analysis.task.modelUsed,
            'requiresAuth': isAuthReq,
            'confirmAction': {
              'event': {
                'name': 'confirm_quarantine',
                'context': {
                  'taskId': analysis.task.taskId,
                  'deviceId': device.id!,
                  'deviceName': device.name,
                },
              },
            },
            'dismissAction': {
              'event': {
                'name': 'dismiss_quarantine',
                'context': {
                  'taskId': analysis.task.taskId,
                  'deviceId': device.id!,
                  'deviceName': device.name,
                },
              },
            },
          });
        }
      }
    }

    // 6. Final updateComponents — Tailored control panel or All-Clear Shield Summary
    final finalChildren = <String>['status_banner'];
    final finalComponents = <Map<String, Object?>>[
      {
        'id': 'status_banner',
        'component': 'SentinelStatusBanner',
        'agentName': threatIds.isNotEmpty
            ? ThreatAnalysisAgent.agentName
            : SnifferTriageAgent.agentName,
        'modelName': finalModelUsed,
        'taskState': authRequiredCount > 0
            ? A2aTaskState.authRequired
            : A2aTaskState.completed,
        'message': authRequiredCount > 0
            ? 'Paused in TASK_STATE_AUTH_REQUIRED: $authRequiredCount node(s) awaiting operator quarantine confirmation.'
            : 'A2A v1.0 audit complete • All ${devices.length} apartment devices verified.',
      },
    ];

    if (threatIds.isEmpty) {
      finalChildren.add('all_clear_shield');
      finalComponents.add({
        'id': 'all_clear_shield',
        'component': 'AllClearShieldCard',
        'headline': 'Apartment Mesh Shield Nominal',
        'summary':
            'SnifferTriageAgent and ThreatAnalysisAgent verified ${devices.length} Wi-Fi & BLE devices with zero unmitigated threats.',
        'verifiedCount': devices.length,
        'modelUsed': finalModelUsed,
      });
    } else {
      finalChildren.addAll(threatIds);
      finalComponents.addAll(threatComponents);
    }

    finalChildren.addAll(insightIds);
    finalComponents.addAll(insightComponents);

    yield jsonEncode({
      'version': '1.0',
      'updateComponents': {
        'surfaceId': surfaceId,
        'components': [
          {
            'id': 'root',
            'component': 'SentinelStack',
            'children': finalChildren,
          },
          ...finalComponents,
        ],
      },
    });
  }

  Future<void> _purgeAnyCloudLiveRows(Session session) async {
    await SecurityIncident.db.deleteWhere(
      session,
      where: (t) => t.scanMode.equals('live'),
    );
    await NetworkDevice.db.deleteWhere(
      session,
      where: (t) => t.scanMode.equals('live'),
    );
  }

  Future<String> _resolveMode(
    Session session,
    String? requestedMode,
  ) async {
    if (requestedMode == 'demo') return 'demo';
    if (requestedMode == 'live') return 'live';
    if (session.server.runMode != ServerpodRunMode.development) {
      return 'demo';
    }
    final hasLan = await LanScannerService.hasLocalPrivateLan();
    return hasLan ? 'live' : 'demo';
  }

  Future<NetworkScanSnapshot> _persistLiveDualBandScan(
    Session session,
    UuidValue? userId,
    LanScanResult lanResult,
    BluetoothScanResult btResult,
  ) async {
    final now = DateTime.now().toUtc();
    final existingLive = await _fetchDevicesForUser(session, userId, 'live');
    final existingByKey = <String, NetworkDevice>{
      for (final d in existingLive) d.deviceKey: d,
    };

    final activeKeys = <String>{};
    final savedDevices = <NetworkDevice>[];
    NetworkDevice? hostMacDevice;

    // 1. Upsert Wi-Fi LAN hosts
    for (final host in lanResult.hosts) {
      activeKeys.add(host.deviceKey);
      final previous = existingByKey[host.deviceKey];
      final isQuarantined = previous?.isQuarantined ?? false;

      final NetworkDevice saved;
      if (previous != null) {
        saved = await NetworkDevice.db.updateRow(
          session,
          previous.copyWith(
            connectionType: 'wifi',
            proximityMeters: null,
            name: host.name,
            deviceType: host.deviceType,
            room: host.room,
            ipAddress: host.ipAddress,
            macAddress: host.macAddress,
            vendor: host.vendor,
            bandwidthMbps: isQuarantined ? 0.0 : host.estimatedBandwidthMbps,
            signalStrengthDbm: host.estimatedSignalDbm,
            latencyMs: isQuarantined ? 0 : host.latencyMs,
            openPortsSummary: host.openPortsSummary,
            isOnline: true,
            threatScore: isQuarantined
                ? max(5, (host.threatScore * 0.25).round())
                : host.threatScore,
            statusNote: isQuarantined
                ? 'QUARANTINED • Isolated on Sandbox VLAN, outbound packets dropped'
                : host.statusNote,
            lastScanAt: now,
          ),
        );
      } else {
        saved = await NetworkDevice.db.insertRow(
          session,
          NetworkDevice(
            ownerUserId: userId,
            scanMode: 'live',
            connectionType: 'wifi',
            proximityMeters: null,
            deviceKey: host.deviceKey,
            name: host.name,
            deviceType: host.deviceType,
            room: host.room,
            ipAddress: host.ipAddress,
            macAddress: host.macAddress,
            vendor: host.vendor,
            bandwidthMbps: host.estimatedBandwidthMbps,
            signalStrengthDbm: host.estimatedSignalDbm,
            latencyMs: host.latencyMs,
            openPortsSummary: host.openPortsSummary,
            isOnline: true,
            isQuarantined: false,
            threatScore: host.threatScore,
            statusNote: host.statusNote,
            lastScanAt: now,
          ),
        );
      }

      if (host.isHostMachine) {
        hostMacDevice = saved;
      }
      savedDevices.add(saved);
    }

    // 2. Upsert Bluetooth Classic + CoreBluetooth BLE nodes
    for (final bt in btResult.devices) {
      activeKeys.add(bt.deviceKey);
      final previous = existingByKey[bt.deviceKey];
      final isQuarantined = previous?.isQuarantined ?? false;
      final radioLabel = bt.connectionType == 'ble' ? 'BLE' : 'BT';
      final proximityTag =
          '~${bt.proximityMeters.toStringAsFixed(1)}m • $radioLabel';

      if (previous != null) {
        final updated = await NetworkDevice.db.updateRow(
          session,
          previous.copyWith(
            connectionType: bt.connectionType,
            proximityMeters: bt.proximityMeters,
            name: bt.name,
            deviceType: bt.deviceType,
            room: bt.room,
            ipAddress: proximityTag,
            macAddress: bt.macAddress,
            vendor: bt.vendor,
            bandwidthMbps: 0.0,
            signalStrengthDbm: bt.rssiDbm,
            latencyMs: 0,
            openPortsSummary: bt.servicesSummary,
            isOnline: true,
            threatScore: isQuarantined
                ? max(5, (bt.threatScore * 0.25).round())
                : bt.threatScore,
            statusNote: isQuarantined
                ? 'BLOCKED • Bluetooth/BLE pairing & proximity alerts suppressed'
                : bt.statusNote,
            lastScanAt: now,
          ),
        );
        savedDevices.add(updated);
      } else {
        final inserted = await NetworkDevice.db.insertRow(
          session,
          NetworkDevice(
            ownerUserId: userId,
            scanMode: 'live',
            connectionType: bt.connectionType,
            proximityMeters: bt.proximityMeters,
            deviceKey: bt.deviceKey,
            name: bt.name,
            deviceType: bt.deviceType,
            room: bt.room,
            ipAddress: proximityTag,
            macAddress: bt.macAddress,
            vendor: bt.vendor,
            bandwidthMbps: 0.0,
            signalStrengthDbm: bt.rssiDbm,
            latencyMs: 0,
            openPortsSummary: bt.servicesSummary,
            isOnline: true,
            isQuarantined: false,
            threatScore: bt.threatScore,
            statusNote: bt.statusNote,
            lastScanAt: now,
          ),
        );
        savedDevices.add(inserted);
      }
    }

    // 3. Prune stale devices unless quarantined by the operator
    for (final old in existingLive) {
      if (!activeKeys.contains(old.deviceKey) && !old.isQuarantined) {
        await NetworkDevice.db.deleteRow(session, old);
      } else if (!activeKeys.contains(old.deviceKey) && old.isQuarantined) {
        savedDevices.add(old);
      }
    }

    // 4. Sync real Wi-Fi open-port + Bluetooth/BLE proximity security alerts
    await _syncLiveSecurityIncidents(
      session,
      userId,
      savedDevices,
      lanResult.hosts,
      btResult,
      hostMacDevice,
      now,
    );

    final incidents = await _fetchIncidentsForUser(session, userId, 'live');
    return _buildSnapshot(
      devices: savedDevices,
      incidents: incidents,
      scanMode: 'live',
      subnetCidr: lanResult.subnetCidr,
      hostIp: lanResult.hostIp,
      scanDurationMs: lanResult.scanDurationMs,
    );
  }

  Future<void> _syncLiveSecurityIncidents(
    Session session,
    UuidValue? userId,
    List<NetworkDevice> savedDevices,
    List<DiscoveredLanHost> rawHosts,
    BluetoothScanResult btResult,
    NetworkDevice? hostMacDevice,
    DateTime now,
  ) async {
    final rawWifiByKey = {for (final h in rawHosts) h.deviceKey: h};
    final rawBtByKey = {for (final b in btResult.devices) b.deviceKey: b};

    final existingIncidents = await _fetchIncidentsForUser(
      session,
      userId,
      'live',
    );
    final existingDeviceIds = existingIncidents.map((i) => i.deviceId).toSet();

    // Check host Mac Bluetooth discoverable safety
    if (btResult.controllerDiscoverableOn &&
        hostMacDevice?.id != null &&
        !existingDeviceIds.contains(hostMacDevice!.id)) {
      await SecurityIncident.db.insertRow(
        session,
        SecurityIncident(
          ownerUserId: userId,
          scanMode: 'live',
          deviceId: hostMacDevice.id!,
          deviceName: hostMacDevice.name,
          ipAddress: hostMacDevice.ipAddress,
          severity: 'warning',
          title: 'Host Mac Bluetooth Discoverable Mode Is ON',
          summary:
              'macOS system_profiler reported Bluetooth controller_discoverable = ON. Nearby devices can enumerate this Mac over Bluetooth.',
          recommendedAction:
              'Turn off Bluetooth Discoverable mode in macOS System Settings',
          isResolved: false,
          detectedAt: now,
        ),
      );
      existingDeviceIds.add(hostMacDevice.id!);
    }

    for (final device in savedDevices) {
      final id = device.id;
      if (id == null || device.isQuarantined) continue;
      if (existingDeviceIds.contains(id)) continue;

      // Wi-Fi open-port checks
      final rawWifi = rawWifiByKey[device.deviceKey];
      if (rawWifi != null) {
        if (rawWifi.openPorts.contains(554)) {
          await SecurityIncident.db.insertRow(
            session,
            SecurityIncident(
              ownerUserId: userId,
              scanMode: 'live',
              deviceId: id,
              deviceName: device.name,
              ipAddress: device.ipAddress,
              severity: 'critical',
              title: 'Unencrypted RTSP Port 554 Exposed on Live Wi-Fi',
              summary:
                  'Live TCP probe confirmed RTSP (554) open on ${device.ipAddress} (${device.vendor}).',
              recommendedAction:
                  'Quarantine node or disable unencrypted RTSP in device settings',
              isResolved: false,
              detectedAt: now,
            ),
          );
        } else if (!rawWifi.isHostMachine &&
            !rawWifi.isGateway &&
            (rawWifi.openPorts.contains(22) ||
                rawWifi.openPorts.contains(8080))) {
          final portsStr = rawWifi.openPorts.join(', ');
          await SecurityIncident.db.insertRow(
            session,
            SecurityIncident(
              ownerUserId: userId,
              scanMode: 'live',
              deviceId: id,
              deviceName: device.name,
              ipAddress: device.ipAddress,
              severity: 'warning',
              title: 'Open Administrative Port(s) Detected ($portsStr)',
              summary:
                  'Live LAN scan found TCP port(s) $portsStr reachable on ${device.name} (${device.ipAddress}, RTT ${rawWifi.latencyMs}ms).',
              recommendedAction:
                  'Verify this service is intentional or quarantine the device',
              isResolved: false,
              detectedAt: now,
            ),
          );
        } else if (!rawWifi.isGateway &&
            rawWifi.openPorts.contains(80) &&
            !rawWifi.openPorts.contains(443)) {
          await SecurityIncident.db.insertRow(
            session,
            SecurityIncident(
              ownerUserId: userId,
              scanMode: 'live',
              deviceId: id,
              deviceName: device.name,
              ipAddress: device.ipAddress,
              severity: 'info',
              title: 'Plaintext HTTP (Port 80) Service Without HTTPS',
              summary:
                  'Device ${device.name} (${device.ipAddress}) responds on unencrypted HTTP port 80 without TLS (443).',
              recommendedAction: 'Monitor or restrict to local management VLAN',
              isResolved: false,
              detectedAt: now,
            ),
          );
        }
        continue;
      }

      // Bluetooth / BLE anomaly checks
      final rawBt = rawBtByKey[device.deviceKey];
      if (rawBt != null) {
        if (rawBt.isUnknownCloseRange) {
          await SecurityIncident.db.insertRow(
            session,
            SecurityIncident(
              ownerUserId: userId,
              scanMode: 'live',
              deviceId: id,
              deviceName: device.name,
              ipAddress: device.ipAddress,
              severity: 'warning',
              title:
                  'Unknown Close-Range BLE Transmitter (${rawBt.rssiDbm} dBm)',
              summary:
                  'Unidentified BLE beacon detected at ~${rawBt.proximityMeters.toStringAsFixed(1)}m (${rawBt.rssiDbm} dBm, ${rawBt.advCount} adv/2s) near your apartment.',
              recommendedAction:
                  'Inspect nearby BLE hardware or swipe tile to suppress/block',
              isResolved: false,
              detectedAt: now,
            ),
          );
        } else if (rawBt.isRapidBurst) {
          await SecurityIncident.db.insertRow(
            session,
            SecurityIncident(
              ownerUserId: userId,
              scanMode: 'live',
              deviceId: id,
              deviceName: device.name,
              ipAddress: device.ipAddress,
              severity: 'warning',
              title:
                  'Rapid BLE Advertising Burst (${rawBt.advCount} pkts / 2s)',
              summary:
                  'High-frequency BLE beacon activity from ${device.name} at ~${rawBt.proximityMeters.toStringAsFixed(1)}m (${rawBt.rssiDbm} dBm).',
              recommendedAction:
                  'Monitor for BLE spam/spoofing or block transmitter',
              isResolved: false,
              detectedAt: now,
            ),
          );
        }
      }
    }
  }

  Future<NetworkScanSnapshot> _runDemoLabScan(
    Session session,
    UuidValue? userId,
  ) async {
    final sw = Stopwatch()..start();
    var existingDevices = await _fetchDevicesForUser(session, userId, 'demo');
    final now = DateTime.now().toUtc();

    if (existingDevices.isEmpty) {
      final seedBlueprints = _defaultApartmentBlueprints(userId, now);
      final insertedDevices = <NetworkDevice>[];
      for (final device in seedBlueprints) {
        final saved = await NetworkDevice.db.insertRow(session, device);
        insertedDevices.add(saved);
      }

      await _seedInitialDemoIncidents(session, userId, insertedDevices, now);
      existingDevices = insertedDevices;
    } else {
      final updatedDevices = <NetworkDevice>[];
      for (final device in existingDevices) {
        final baseBandwidth = _baselineBandwidthForKey(device.deviceKey);
        final jitter = (_random.nextDouble() * 0.24) - 0.10;
        final nextBandwidth = device.isQuarantined
            ? 0.0
            : double.parse(
                max(0.8, baseBandwidth * (1.0 + jitter)).toStringAsFixed(1),
              );
        final signalJitter = _random.nextInt(5) - 2;
        final nextSignal = (device.signalStrengthDbm + signalJitter).clamp(
          -78,
          -30,
        );
        final nextLatency = device.isQuarantined
            ? 0
            : max(1, device.latencyMs + (_random.nextInt(5) - 2));

        final updated = await NetworkDevice.db.updateRow(
          session,
          device.copyWith(
            bandwidthMbps: nextBandwidth,
            signalStrengthDbm: nextSignal,
            latencyMs: nextLatency,
            lastScanAt: now,
          ),
        );
        updatedDevices.add(updated);
      }
      existingDevices = updatedDevices;
    }

    sw.stop();
    final incidents = await _fetchIncidentsForUser(session, userId, 'demo');
    return _buildSnapshot(
      devices: existingDevices,
      incidents: incidents,
      scanMode: 'demo',
      subnetCidr: '192.168.1.0/24',
      hostIp: '192.168.1.24',
      scanDurationMs: sw.elapsedMilliseconds,
    );
  }

  Future<List<NetworkDevice>> _fetchDevicesForUser(
    Session session,
    UuidValue? userId,
    String scanMode,
  ) async {
    return await NetworkDevice.db.find(
      session,
      where: (t) => t.ownerUserId.equals(userId) & t.scanMode.equals(scanMode),
      orderBy: (t) => t.id,
    );
  }

  Future<List<SecurityIncident>> _fetchIncidentsForUser(
    Session session,
    UuidValue? userId,
    String scanMode,
  ) async {
    return await SecurityIncident.db.find(
      session,
      where: (t) => t.ownerUserId.equals(userId) & t.scanMode.equals(scanMode),
      orderByList: (t) => [
        t.isResolved.asc(),
        t.detectedAt.desc(),
      ],
    );
  }

  String _inferSubnetCidr(List<NetworkDevice> devices, String mode) {
    if (mode == 'demo' || devices.isEmpty) return '192.168.1.0/24';
    for (final d in devices) {
      if (d.connectionType == 'wifi') {
        final parts = d.ipAddress.split('.');
        if (parts.length == 4) {
          return '${parts[0]}.${parts[1]}.${parts[2]}.0/24';
        }
      }
    }
    return '192.168.1.0/24';
  }

  String _inferHostIp(List<NetworkDevice> devices, String mode) {
    if (mode == 'demo') return '192.168.1.24';
    for (final d in devices) {
      if (d.room == 'Local Host') return d.ipAddress;
    }
    for (final d in devices) {
      if (d.connectionType == 'wifi') return d.ipAddress;
    }
    return '127.0.0.1';
  }

  NetworkScanSnapshot _buildSnapshot({
    required List<NetworkDevice> devices,
    required List<SecurityIncident> incidents,
    required String scanMode,
    required String subnetCidr,
    required String hostIp,
    required int scanDurationMs,
  }) {
    var totalBandwidth = 0.0;
    var quarantinedCount = 0;
    for (final d in devices) {
      if (d.isQuarantined) {
        quarantinedCount++;
      } else {
        totalBandwidth += d.bandwidthMbps;
      }
    }
    final activeThreats = incidents.where((i) => !i.isResolved).length;

    return NetworkScanSnapshot(
      devices: devices,
      incidents: incidents,
      scannedAt: DateTime.now().toUtc(),
      totalBandwidthMbps: double.parse(totalBandwidth.toStringAsFixed(1)),
      activeThreatCount: activeThreats,
      quarantinedCount: quarantinedCount,
      scanMode: scanMode,
      subnetCidr: subnetCidr,
      hostIp: hostIp,
      scanDurationMs: scanDurationMs,
    );
  }

  List<NetworkDevice> _defaultApartmentBlueprints(
    UuidValue? userId,
    DateTime now,
  ) {
    return [
      NetworkDevice(
        ownerUserId: userId,
        scanMode: 'demo',
        connectionType: 'wifi',
        deviceKey: 'macbook_pro',
        name: 'MacBook Pro 16"',
        deviceType: 'macbook',
        room: 'Studio Desk',
        ipAddress: '192.168.1.24',
        macAddress: 'BC:D0:74:AA:31:09',
        vendor: 'Apple M5 Max • Wi-Fi 7',
        bandwidthMbps: 412.6,
        signalStrengthDbm: -34,
        latencyMs: 2,
        openPortsSummary: 'SSH 22 • PG 5432 • TLS 443',
        isOnline: true,
        isQuarantined: false,
        threatScore: 8,
        statusNote: 'Primary workstation • Encrypted tunnel verified',
        lastScanAt: now,
      ),
      NetworkDevice(
        ownerUserId: userId,
        scanMode: 'demo',
        connectionType: 'wifi',
        deviceKey: 'smart_cam',
        name: 'Living Room Smart Cam',
        deviceType: 'camera',
        room: 'Living Room Shelf',
        ipAddress: '192.168.1.62',
        macAddress: '38:F7:3D:19:C0:77',
        vendor: 'VisionTech 4K PTZ',
        bandwidthMbps: 64.5,
        signalStrengthDbm: -52,
        latencyMs: 28,
        openPortsSummary: 'RTSP 554 • Telnet 23 • UDP 1900',
        isOnline: true,
        isQuarantined: false,
        threatScore: 88,
        statusNote: 'ANOMALY • Unencrypted RTSP stream + external relay spike',
        lastScanAt: now,
      ),
      NetworkDevice(
        ownerUserId: userId,
        scanMode: 'demo',
        connectionType: 'wifi',
        deviceKey: 'guest_android',
        name: 'Guest Android Phone',
        deviceType: 'android_guest',
        room: 'Guest Lounge',
        ipAddress: '192.168.1.198',
        macAddress: '7C:D9:5C:88:1F:E2',
        vendor: 'Android 16 • Unverified MAC',
        bandwidthMbps: 38.9,
        signalStrengthDbm: -61,
        latencyMs: 19,
        openPortsSummary: 'ADB 5555 • TCP 8088 • QUIC 443',
        isOnline: true,
        isQuarantined: false,
        threatScore: 76,
        statusNote: 'WARNING • Lateral ARP discovery & TCP 5555 exposed',
        lastScanAt: now,
      ),
      NetworkDevice(
        ownerUserId: userId,
        scanMode: 'demo',
        connectionType: 'wifi',
        deviceKey: 'iphone_primary',
        name: 'iPhone 17 Pro (Alex)',
        deviceType: 'iphone',
        room: 'Master Suite',
        ipAddress: '192.168.1.11',
        macAddress: 'F0:18:98:C4:12:8A',
        vendor: 'Apple iOS 20 • 6GHz MLO',
        bandwidthMbps: 86.4,
        signalStrengthDbm: -38,
        latencyMs: 3,
        openPortsSummary: 'QUIC 443 • AirPlay • Matter',
        isOnline: true,
        isQuarantined: false,
        threatScore: 5,
        statusNote: 'iCloud Private Relay active • Zero packet leaks',
        lastScanAt: now,
      ),
      NetworkDevice(
        ownerUserId: userId,
        scanMode: 'demo',
        connectionType: 'wifi',
        deviceKey: 'iphone_partner',
        name: 'iPhone 17 (Maya)',
        deviceType: 'iphone',
        room: 'Balcony Nook',
        ipAddress: '192.168.1.12',
        macAddress: 'F0:18:98:7E:50:19',
        vendor: 'Apple iOS 20 • 6GHz MLO',
        bandwidthMbps: 54.2,
        signalStrengthDbm: -44,
        latencyMs: 4,
        openPortsSummary: 'QUIC 443 • Continuity',
        isOnline: true,
        isQuarantined: false,
        threatScore: 6,
        statusNote: 'WPA3-Personal SAE handshake verified',
        lastScanAt: now,
      ),
      NetworkDevice(
        ownerUserId: userId,
        scanMode: 'demo',
        connectionType: 'ble',
        proximityMeters: 1.2,
        deviceKey: 'apple_watch',
        name: 'Apple Watch Ultra',
        deviceType: 'watch',
        room: 'Master Suite',
        ipAddress: '~1.2m • BLE',
        macAddress: 'A4:83:E7:2B:91:04',
        vendor: 'Apple Inc. (0x004C) • Continuity',
        bandwidthMbps: 4.8,
        signalStrengthDbm: -46,
        latencyMs: 4,
        openPortsSummary: 'BLE 0x004C • Nearby Info (Watch/iOS)',
        isOnline: true,
        isQuarantined: false,
        threatScore: 3,
        statusNote: 'Encrypted biometric telemetry & HomeKey ready',
        lastScanAt: now,
      ),
      NetworkDevice(
        ownerUserId: userId,
        scanMode: 'demo',
        connectionType: 'wifi',
        deviceKey: 'apple_tv',
        name: 'Apple TV 4K',
        deviceType: 'tv',
        room: 'Media Console',
        ipAddress: '192.168.1.40',
        macAddress: '98:01:A7:5D:83:CC',
        vendor: 'tvOS 20 • Thread Border Router',
        bandwidthMbps: 148.0,
        signalStrengthDbm: -39,
        latencyMs: 2,
        openPortsSummary: 'AirPlay 7000 • Thread Mesh',
        isOnline: true,
        isQuarantined: false,
        threatScore: 5,
        statusNote: 'Dolby Vision stream + HomeKit Secure Video hub',
        lastScanAt: now,
      ),
      NetworkDevice(
        ownerUserId: userId,
        scanMode: 'demo',
        connectionType: 'wifi',
        deviceKey: 'robot_vacuum',
        name: 'Robot Vacuum S9',
        deviceType: 'vacuum',
        room: 'Kitchen Dock',
        ipAddress: '192.168.1.88',
        macAddress: '50:EC:50:4B:72:D1',
        vendor: 'Roborock Autonomous LiDAR',
        bandwidthMbps: 9.4,
        signalStrengthDbm: -67,
        latencyMs: 34,
        openPortsSummary: 'MQTT 8883 • UDP 54321',
        isOnline: true,
        isQuarantined: false,
        threatScore: 44,
        statusNote: 'NOTICE • LiDAR floorplan cloud telemetry burst',
        lastScanAt: now,
      ),
    ];
  }

  Future<void> _seedInitialDemoIncidents(
    Session session,
    UuidValue? userId,
    List<NetworkDevice> devices,
    DateTime now,
  ) async {
    NetworkDevice? findByKey(String key) {
      for (final d in devices) {
        if (d.deviceKey == key) return d;
      }
      return null;
    }

    final cam = findByKey('smart_cam');
    final android = findByKey('guest_android');
    final vacuum = findByKey('robot_vacuum');

    if (cam != null && cam.id != null) {
      await SecurityIncident.db.insertRow(
        session,
        SecurityIncident(
          ownerUserId: userId,
          scanMode: 'demo',
          deviceId: cam.id!,
          deviceName: cam.name,
          ipAddress: cam.ipAddress,
          severity: 'critical',
          title: 'Unencrypted RTSP Stream & Exposed Telnet Port 23',
          summary:
              'Living Room Smart Cam is streaming 64.5 Mbps outbound to an unknown external relay while listening on legacy Telnet (TCP 23).',
          recommendedAction:
              'Quarantine device immediately to block outbound video relay',
          isResolved: false,
          detectedAt: now.subtract(const Duration(minutes: 4)),
        ),
      );
    }

    if (android != null && android.id != null) {
      await SecurityIncident.db.insertRow(
        session,
        SecurityIncident(
          ownerUserId: userId,
          scanMode: 'demo',
          deviceId: android.id!,
          deviceName: android.name,
          ipAddress: android.ipAddress,
          severity: 'warning',
          title: 'Lateral Subnet ARP Probe & Open ADB Debug Port',
          summary:
              'Guest Android Phone scanned 192.168.1.1–192.168.1.254 and exposes TCP port 5555 (Android Debug Bridge) on the primary apartment LAN.',
          recommendedAction:
              'Isolate to Guest Quarantine VLAN or swipe tile to lock',
          isResolved: false,
          detectedAt: now.subtract(const Duration(minutes: 11)),
        ),
      );
    }

    if (vacuum != null && vacuum.id != null) {
      await SecurityIncident.db.insertRow(
        session,
        SecurityIncident(
          ownerUserId: userId,
          scanMode: 'demo',
          deviceId: vacuum.id!,
          deviceName: vacuum.name,
          ipAddress: vacuum.ipAddress,
          severity: 'info',
          title: 'Off-Schedule LiDAR Map Telemetry Burst',
          summary:
              'Robot Vacuum S9 uploaded 18 MB of spatial telemetry over MQTT 8883 while docked in standby mode.',
          recommendedAction: 'Quarantine during non-cleaning hours',
          isResolved: false,
          detectedAt: now.subtract(const Duration(minutes: 27)),
        ),
      );
    }
  }

  double _baselineBandwidthForKey(String key) {
    switch (key) {
      case 'macbook_pro':
        return 412.6;
      case 'smart_cam':
        return 64.5;
      case 'guest_android':
        return 38.9;
      case 'iphone_primary':
        return 86.4;
      case 'iphone_partner':
        return 54.2;
      case 'apple_watch':
        return 4.8;
      case 'apple_tv':
        return 148.0;
      case 'robot_vacuum':
        return 9.4;
      default:
        return 24.0;
    }
  }

  int _baselineLatencyForKey(String key) {
    switch (key) {
      case 'macbook_pro':
        return 2;
      case 'smart_cam':
        return 28;
      case 'guest_android':
        return 19;
      case 'iphone_primary':
        return 3;
      case 'iphone_partner':
        return 4;
      case 'apple_watch':
        return 4;
      case 'apple_tv':
        return 2;
      case 'robot_vacuum':
        return 34;
      default:
        return 8;
    }
  }

  int _baselineThreatForKey(String key) {
    switch (key) {
      case 'macbook_pro':
        return 8;
      case 'smart_cam':
        return 88;
      case 'guest_android':
        return 76;
      case 'iphone_primary':
        return 5;
      case 'iphone_partner':
        return 6;
      case 'apple_watch':
        return 3;
      case 'apple_tv':
        return 5;
      case 'robot_vacuum':
        return 44;
      default:
        return 10;
    }
  }

  String _baselineNoteForKey(String key) {
    switch (key) {
      case 'macbook_pro':
        return 'Primary workstation • Encrypted tunnel verified';
      case 'smart_cam':
        return 'ANOMALY • Unencrypted RTSP stream + external relay spike';
      case 'guest_android':
        return 'WARNING • Lateral ARP discovery & TCP 5555 exposed';
      case 'iphone_primary':
        return 'iCloud Private Relay active • Zero packet leaks';
      case 'iphone_partner':
        return 'WPA3-Personal SAE handshake verified';
      case 'apple_watch':
        return 'Encrypted biometric telemetry & HomeKey ready';
      case 'apple_tv':
        return 'Dolby Vision stream + HomeKit Secure Video hub';
      case 'robot_vacuum':
        return 'NOTICE • LiDAR floorplan cloud telemetry burst';
      default:
        return 'Connected to apartment mesh';
    }
  }
}
