import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Result of a real macOS Bluetooth Classic + CoreBluetooth BLE passive scan.
class BluetoothScanResult {
  final bool controllerDiscoverableOn;
  final String bleHelperStatus;
  final List<DiscoveredBluetoothDevice> devices;

  const BluetoothScanResult({
    required this.controllerDiscoverableOn,
    required this.bleHelperStatus,
    required this.devices,
  });

  static const BluetoothScanResult empty = BluetoothScanResult(
    controllerDiscoverableOn: false,
    bleHelperStatus: 'skipped',
    devices: [],
  );
}

/// Telemetry for a single connected Classic Bluetooth or nearby passive BLE node.
class DiscoveredBluetoothDevice {
  final String deviceKey;
  final String name;
  final String deviceType;
  final String connectionType; // 'bluetooth' or 'ble'
  final String room;
  final String macAddress;
  final String vendor;
  final int rssiDbm;
  final double proximityMeters;
  final int advCount;
  final bool isUnknownCloseRange;
  final bool isRapidBurst;
  final String servicesSummary;
  final int threatScore;
  final String statusNote;

  const DiscoveredBluetoothDevice({
    required this.deviceKey,
    required this.name,
    required this.deviceType,
    required this.connectionType,
    required this.room,
    required this.macAddress,
    required this.vendor,
    required this.rssiDbm,
    required this.proximityMeters,
    required this.advCount,
    required this.isUnknownCloseRange,
    required this.isRapidBurst,
    required this.servicesSummary,
    required this.threatScore,
    required this.statusNote,
  });
}

/// Scans macOS Classic Bluetooth (`system_profiler SPBluetoothDataType -json`)
/// and nearby BLE transmitters via the native Swift `CoreBluetooth` helper
/// compiled into `.dart_tool/ble_sonar_helper`.
/// Gracefully returns [BluetoothScanResult.empty] on Linux / Serverpod Cloud.
class BluetoothScannerService {
  static const String _helperBinaryRelPath = '.dart_tool/ble_sonar_helper';
  static const String _helperSourceRelPath = 'tool/ble_sonar_helper.swift';

  static Future<BluetoothScanResult> scanBluetoothAndBle() async {
    if (!Platform.isMacOS) {
      return BluetoothScanResult.empty;
    }

    final results = await Future.wait<Object>([
      _scanSystemProfilerBluetooth(),
      _scanCoreBluetoothBle(),
    ]);

    final profilerResult = results[0] as _ProfilerBluetoothResult;
    final bleResult = results[1] as _CoreBluetoothResult;

    final merged = <DiscoveredBluetoothDevice>[
      ...profilerResult.devices,
      ...bleResult.devices,
    ];

    return BluetoothScanResult(
      controllerDiscoverableOn: profilerResult.controllerDiscoverableOn,
      bleHelperStatus: bleResult.status,
      devices: merged,
    );
  }

  /// Estimates proximity in meters from BLE/BT RSSI using log-distance path loss.
  static double estimateProximityMeters(int rssiDbm) {
    const txPowerAt1m = -59.0;
    const pathLossExponent = 2.4;
    final meters = pow(
      10.0,
      (txPowerAt1m - rssiDbm) / (10.0 * pathLossExponent),
    ).toDouble().clamp(0.3, 25.0);
    return double.parse(meters.toStringAsFixed(1));
  }

  static Future<_ProfilerBluetoothResult> _scanSystemProfilerBluetooth() async {
    try {
      final result = await Process.run('system_profiler', [
        'SPBluetoothDataType',
        '-json',
      ]).timeout(const Duration(seconds: 3));
      if (result.exitCode != 0) {
        return const _ProfilerBluetoothResult(
          controllerDiscoverableOn: false,
          devices: [],
        );
      }

      final decoded = jsonDecode(result.stdout.toString());
      if (decoded is! Map<String, dynamic>) {
        return const _ProfilerBluetoothResult(
          controllerDiscoverableOn: false,
          devices: [],
        );
      }

      final btList = decoded['SPBluetoothDataType'];
      if (btList is! List || btList.isEmpty) {
        return const _ProfilerBluetoothResult(
          controllerDiscoverableOn: false,
          devices: [],
        );
      }

      final root = btList.first;
      if (root is! Map<String, dynamic>) {
        return const _ProfilerBluetoothResult(
          controllerDiscoverableOn: false,
          devices: [],
        );
      }

      var discoverableOn = false;
      final controllerProps = root['controller_properties'];
      if (controllerProps is Map<String, dynamic>) {
        final disc =
            controllerProps['controller_discoverable']
                ?.toString()
                .toLowerCase() ??
            '';
        if (disc == 'attrib_on' || disc == 'on' || disc == 'true') {
          discoverableOn = true;
        }
      }

      final devices = <DiscoveredBluetoothDevice>[];
      final connected = root['device_connected'];
      if (connected is List) {
        for (final entry in connected) {
          if (entry is! Map<String, dynamic>) continue;
          for (final kv in entry.entries) {
            final name = kv.key;
            final details = kv.value is Map<String, dynamic>
                ? kv.value as Map<String, dynamic>
                : const <String, dynamic>{};
            final mac =
                details['device_address']?.toString().toUpperCase() ??
                'BT:PAIRED:HOST';
            final minorType =
                details['device_minorType']?.toString() ?? 'Bluetooth Device';
            final rssiRaw = int.tryParse(
              details['device_rssi']?.toString() ?? '',
            );
            final rssi = rssiRaw ?? -46;
            final proximity = estimateProximityMeters(rssi);
            final deviceType = _classifyClassicBtType(name, minorType);

            devices.add(
              DiscoveredBluetoothDevice(
                deviceKey:
                    'bt_${mac.replaceAll(':', '').toLowerCase()}_${name.hashCode.abs()}',
                name: name,
                deviceType: deviceType,
                connectionType: 'bluetooth',
                room: 'Paired Bluetooth',
                macAddress: mac,
                vendor: 'Bluetooth Classic • $minorType',
                rssiDbm: rssi,
                proximityMeters: proximity,
                advCount: 1,
                isUnknownCloseRange: false,
                isRapidBurst: false,
                servicesSummary: 'BT Paired • $minorType',
                threatScore: 4,
                statusNote:
                    'Paired & encrypted Bluetooth peripheral (~${proximity.toStringAsFixed(1)}m)',
              ),
            );
          }
        }
      }

      return _ProfilerBluetoothResult(
        controllerDiscoverableOn: discoverableOn,
        devices: devices,
      );
    } catch (_) {
      return const _ProfilerBluetoothResult(
        controllerDiscoverableOn: false,
        devices: [],
      );
    }
  }

  static Future<_CoreBluetoothResult> _scanCoreBluetoothBle() async {
    try {
      final binaryFile = await _ensureHelperBinaryCompiled();
      if (binaryFile == null) {
        return const _CoreBluetoothResult(status: 'not_compiled', devices: []);
      }

      final result = await Process.run(
        binaryFile.path,
        const [],
      ).timeout(const Duration(seconds: 4));

      if (result.exitCode != 0) {
        return const _CoreBluetoothResult(status: 'error', devices: []);
      }

      final rawOut = result.stdout.toString().trim();
      if (rawOut.isEmpty) {
        return const _CoreBluetoothResult(status: 'empty', devices: []);
      }

      final decoded = jsonDecode(rawOut);
      if (decoded is! Map<String, dynamic>) {
        return const _CoreBluetoothResult(status: 'parse_error', devices: []);
      }

      final status = decoded['status']?.toString() ?? 'ok';
      final rawDevices = decoded['devices'];
      if (rawDevices is! List) {
        return _CoreBluetoothResult(status: status, devices: const []);
      }

      final discovered = <DiscoveredBluetoothDevice>[];
      // Keep top 8 strongest/most relevant nearby BLE transmitters to keep Bento Grid crisp
      final capped = rawDevices.take(8);
      for (final item in capped) {
        if (item is! Map<String, dynamic>) continue;
        final id = item['id']?.toString() ?? '';
        final rawName = (item['name']?.toString() ?? '').trim();
        final rssi = (item['rssi'] as num?)?.toInt() ?? -75;
        final advCount = (item['advCount'] as num?)?.toInt() ?? 1;
        final companyId = (item['companyId'] as num?)?.toInt();
        final appleType = (item['appleContinuityType'] as num?)?.toInt();
        final isConnectable = item['isConnectable'] == true;

        final proximity = estimateProximityMeters(rssi);
        final isApple = companyId == 0x004C;
        final shortId = id.length >= 8 ? id.substring(0, 8).toUpperCase() : id;

        final isNamed = rawName.isNotEmpty;
        final isUnknownClose = !isNamed && !isApple && rssi > -55;
        final isRapidBurst = advCount >= 18;

        final classified = _classifyBleNode(
          rawName: rawName,
          shortId: shortId,
          isApple: isApple,
          appleType: appleType,
          companyId: companyId,
        );

        var threatScore = 10;
        var statusNote =
            'Passive BLE beacon (~${proximity.toStringAsFixed(1)}m • $advCount adv/2s)';

        if (isUnknownClose && isRapidBurst) {
          threatScore = 82;
          statusNote =
              'ALERT • Unknown close-range BLE transmitter ($rssi dBm, $advCount bursts/2s)';
        } else if (isUnknownClose) {
          threatScore = 72;
          statusNote =
              'WARNING • Unknown close-range BLE beacon (~${proximity.toStringAsFixed(1)}m, $rssi dBm)';
        } else if (isRapidBurst) {
          threatScore = 64;
          statusNote =
              'WARNING • Rapid BLE advertising burst ($advCount pkts/2s) near apartment';
        } else if (isApple) {
          threatScore = 6;
          statusNote =
              'Apple Continuity BLE 0x004C (~${proximity.toStringAsFixed(1)}m • $rssi dBm)';
        }

        final servicesSummary = isApple
            ? 'BLE 0x004C • ${_appleContinuityLabel(appleType)}'
            : (isConnectable
                  ? 'BLE Connectable • $advCount adv/2s'
                  : 'BLE Beacon • $advCount adv/2s');

        discovered.add(
          DiscoveredBluetoothDevice(
            deviceKey: 'ble_${shortId.toLowerCase()}',
            name: classified.displayName,
            deviceType: classified.deviceType,
            connectionType: 'ble',
            room: 'BLE Proximity (~${proximity.toStringAsFixed(1)}m)',
            macAddress: 'BLE-$shortId',
            vendor: classified.vendor,
            rssiDbm: rssi,
            proximityMeters: proximity,
            advCount: advCount,
            isUnknownCloseRange: isUnknownClose,
            isRapidBurst: isRapidBurst,
            servicesSummary: servicesSummary,
            threatScore: threatScore,
            statusNote: statusNote,
          ),
        );
      }

      return _CoreBluetoothResult(status: status, devices: discovered);
    } catch (_) {
      return const _CoreBluetoothResult(status: 'exception', devices: []);
    }
  }

  static Future<File?> _ensureHelperBinaryCompiled() async {
    final binary = File(_helperBinaryRelPath);
    if (binary.existsSync()) {
      return binary;
    }

    final source = File(_helperSourceRelPath);
    if (!source.existsSync()) {
      return null;
    }

    try {
      binary.parent.createSync(recursive: true);
      final compile = await Process.run('swiftc', [
        '-O',
        source.path,
        '-o',
        binary.path,
        '-framework',
        'CoreBluetooth',
        '-framework',
        'Foundation',
      ]).timeout(const Duration(seconds: 15));
      if (compile.exitCode == 0 && binary.existsSync()) {
        return binary;
      }
    } catch (_) {
      // Swift toolchain unavailable
    }
    return null;
  }

  static String _classifyClassicBtType(String name, String minorType) {
    final lower = '$name $minorType'.toLowerCase();
    if (lower.contains('watch')) return 'watch';
    if (lower.contains('airpods') ||
        lower.contains('headphone') ||
        lower.contains('speaker') ||
        lower.contains('audio')) {
      return 'bluetooth_audio';
    }
    if (lower.contains('mouse') ||
        lower.contains('trackpad') ||
        lower.contains('keyboard')) {
      return 'bluetooth_peripheral';
    }
    if (lower.contains('iphone') || lower.contains('ipad')) return 'iphone';
    return 'bluetooth_peripheral';
  }

  static _BleNodeClassification _classifyBleNode({
    required String rawName,
    required String shortId,
    required bool isApple,
    required int? appleType,
    required int? companyId,
  }) {
    final lowerName = rawName.toLowerCase();

    if (lowerName.contains('watch')) {
      return _BleNodeClassification(
        displayName: rawName,
        deviceType: 'watch',
        vendor: 'Apple Continuity • BLE',
      );
    }

    if (isApple) {
      if (appleType == 0x10) {
        return _BleNodeClassification(
          displayName: rawName.isNotEmpty
              ? rawName
              : 'Apple Watch / Nearby iOS ($shortId)',
          deviceType: 'watch',
          vendor: 'Apple Inc. (0x004C) • Continuity',
        );
      }
      if (appleType == 0x07) {
        return _BleNodeClassification(
          displayName: rawName.isNotEmpty
              ? rawName
              : 'Apple AirPods ($shortId)',
          deviceType: 'bluetooth_audio',
          vendor: 'Apple Inc. (0x004C) • Audio BLE',
        );
      }
      if (appleType == 0x12) {
        return _BleNodeClassification(
          displayName: rawName.isNotEmpty
              ? rawName
              : 'Apple FindMy / AirTag ($shortId)',
          deviceType: 'ble_tracker',
          vendor: 'Apple Inc. (0x004C) • FindMy',
        );
      }
      return _BleNodeClassification(
        displayName: rawName.isNotEmpty
            ? rawName
            : 'Apple BLE Device ($shortId)',
        deviceType: 'iphone',
        vendor: 'Apple Inc. (0x004C) • BLE',
      );
    }

    if (lowerName.contains('airpods') ||
        lowerName.contains('bose') ||
        lowerName.contains('sony') ||
        lowerName.contains('jbl') ||
        lowerName.contains('beats')) {
      return _BleNodeClassification(
        displayName: rawName,
        deviceType: 'bluetooth_audio',
        vendor: 'Bluetooth Audio • BLE',
      );
    }

    if (rawName.isNotEmpty) {
      return _BleNodeClassification(
        displayName: rawName,
        deviceType: 'ble_tracker',
        vendor: companyId != null
            ? 'BLE Vendor 0x${companyId.toRadixString(16).toUpperCase().padLeft(4, '0')}'
            : 'BLE Peripheral',
      );
    }

    return _BleNodeClassification(
      displayName: 'Unknown BLE Beacon ($shortId)',
      deviceType: 'ble_tracker',
      vendor: companyId != null
          ? 'Unidentified BLE (0x${companyId.toRadixString(16).toUpperCase().padLeft(4, '0')})'
          : 'Unidentified BLE Transmitter',
    );
  }

  static String _appleContinuityLabel(int? appleType) {
    switch (appleType) {
      case 0x10:
        return 'Nearby Info (Watch/iOS)';
      case 0x07:
        return 'Proximity Pairing (AirPods)';
      case 0x12:
        return 'FindMy / AirTag';
      case 0x0C:
        return 'Handoff';
      case 0x09:
        return 'AirPlay Target';
      default:
        return 'Continuity';
    }
  }
}

class _ProfilerBluetoothResult {
  final bool controllerDiscoverableOn;
  final List<DiscoveredBluetoothDevice> devices;

  const _ProfilerBluetoothResult({
    required this.controllerDiscoverableOn,
    required this.devices,
  });
}

class _CoreBluetoothResult {
  final String status;
  final List<DiscoveredBluetoothDevice> devices;

  const _CoreBluetoothResult({
    required this.status,
    required this.devices,
  });
}

class _BleNodeClassification {
  final String displayName;
  final String deviceType;
  final String vendor;

  const _BleNodeClassification({
    required this.displayName,
    required this.deviceType,
    required this.vendor,
  });
}
