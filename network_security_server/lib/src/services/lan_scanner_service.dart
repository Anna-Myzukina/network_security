import 'dart:async';
import 'dart:io';

/// Result of a real local Wi-Fi / LAN sweep on the host machine.
class LanScanResult {
  final String subnetCidr;
  final String hostIp;
  final String interfaceName;
  final int scanDurationMs;
  final List<DiscoveredLanHost> hosts;

  const LanScanResult({
    required this.subnetCidr,
    required this.hostIp,
    required this.interfaceName,
    required this.scanDurationMs,
    required this.hosts,
  });
}

/// Raw telemetry discovered for a single live device on the local subnet.
class DiscoveredLanHost {
  final String deviceKey;
  final String name;
  final String deviceType;
  final String room;
  final String ipAddress;
  final String macAddress;
  final String vendor;
  final int latencyMs;
  final int estimatedSignalDbm;
  final double estimatedBandwidthMbps;
  final List<int> openPorts;
  final String openPortsSummary;
  final int threatScore;
  final String statusNote;
  final bool isHostMachine;
  final bool isGateway;

  const DiscoveredLanHost({
    required this.deviceKey,
    required this.name,
    required this.deviceType,
    required this.room,
    required this.ipAddress,
    required this.macAddress,
    required this.vendor,
    required this.latencyMs,
    required this.estimatedSignalDbm,
    required this.estimatedBandwidthMbps,
    required this.openPorts,
    required this.openPortsSummary,
    required this.threatScore,
    required this.statusNote,
    required this.isHostMachine,
    required this.isGateway,
  });
}

class _LocalNetworkInfo {
  final String interfaceName;
  final String hostIp;
  final String subnetPrefix;

  const _LocalNetworkInfo({
    required this.interfaceName,
    required this.hostIp,
    required this.subnetPrefix,
  });

  String get subnetCidr => '$subnetPrefix.0/24';
}

class _ArpEntry {
  final String ip;
  final String mac;
  final String? arpHostname;
  final String? iface;

  const _ArpEntry({
    required this.ip,
    required this.mac,
    this.arpHostname,
    this.iface,
  });
}

/// Real local Wi-Fi / LAN scanner for macOS & Linux Serverpod hosts.
/// Uses `NetworkInterface.list()`, parallel lightweight subnet probes,
/// `arp -a`, reverse DNS, Bonjour (`dns-sd`) hints, MAC OUI vendor lookup,
/// real latency measurement, and quick TCP port checks.
class LanScannerService {
  static const List<int> _targetPorts = [
    22,
    53,
    80,
    443,
    554,
    5000,
    7000,
    8080,
  ];

  static const Map<int, String> _portLabels = {
    22: 'SSH 22',
    53: 'DNS 53',
    80: 'HTTP 80',
    443: 'HTTPS 443',
    554: 'RTSP 554',
    5000: 'AirPlay/HTTP 5000',
    7000: 'AirPlay 7000',
    8080: 'HTTP-Alt 8080',
  };

  /// Detects whether this host has a real private `/24` local network.
  static Future<bool> hasLocalPrivateLan() async {
    return (await _detectActivePrivateInterface()) != null;
  }

  /// Performs a fast real local subnet sweep (~2–3 seconds total).
  /// Returns `null` if no private RFC1918 LAN interface is available (e.g. Cloud).
  static Future<LanScanResult?> scanLocalNetwork() async {
    final stopwatch = Stopwatch()..start();
    final netInfo = await _detectActivePrivateInterface();
    if (netInfo == null) {
      return null;
    }

    // 1. Kick off Bonjour/mDNS hint collection and parallel subnet wake-up sweep concurrently.
    final bonjourFuture = _collectBonjourHints();
    final hostMacFuture = _detectHostMacAddress(netInfo.interfaceName);
    await _fastSubnetWakeSweep(netInfo.subnetPrefix, netInfo.hostIp);

    // 2. Read OS ARP cache after the wake-up sweep.
    final arpEntries = await _readArpTable(netInfo.subnetPrefix);
    final bonjourHints = await bonjourFuture;
    final hostMac = await hostMacFuture;

    // 3. Ensure host machine is always included.
    final entriesByIp = <String, _ArpEntry>{};
    for (final entry in arpEntries) {
      entriesByIp[entry.ip] = entry;
    }
    entriesByIp.putIfAbsent(
      netInfo.hostIp,
      () => _ArpEntry(
        ip: netInfo.hostIp,
        mac: hostMac,
        arpHostname: Platform.localHostname,
        iface: netInfo.interfaceName,
      ),
    );

    // 4. Enrich every discovered host in parallel (latency, reverse DNS, port checks, OUI).
    final sortedIps = entriesByIp.keys.toList()
      ..sort((a, b) => _lastOctet(a).compareTo(_lastOctet(b)));

    final discoveredHosts = await Future.wait(
      sortedIps.map((ip) {
        final entry = entriesByIp[ip]!;
        return _enrichHost(
          entry: entry,
          isHostMachine: ip == netInfo.hostIp,
          bonjourHints: bonjourHints,
        );
      }),
    );

    stopwatch.stop();
    return LanScanResult(
      subnetCidr: netInfo.subnetCidr,
      hostIp: netInfo.hostIp,
      interfaceName: netInfo.interfaceName,
      scanDurationMs: stopwatch.elapsedMilliseconds,
      hosts: discoveredHosts,
    );
  }

  static Future<_LocalNetworkInfo?> _detectActivePrivateInterface() async {
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        includeLinkLocal: false,
        type: InternetAddressType.IPv4,
      );

      _LocalNetworkInfo? fallback;
      for (final iface in interfaces) {
        final nameLower = iface.name.toLowerCase();
        // Skip Docker/bridge/VPN virtual tunnels when looking for home Wi-Fi
        if (nameLower.startsWith('utun') ||
            nameLower.startsWith('awdl') ||
            nameLower.startsWith('llw') ||
            nameLower.startsWith('bridge') ||
            nameLower.startsWith('docker') ||
            nameLower.startsWith('veth') ||
            nameLower.startsWith('lo')) {
          continue;
        }

        for (final addr in iface.addresses) {
          final ip = addr.address;
          if (!_isPrivateIpv4(ip)) continue;
          final parts = ip.split('.');
          if (parts.length != 4) continue;

          final candidate = _LocalNetworkInfo(
            interfaceName: iface.name,
            hostIp: ip,
            subnetPrefix: '${parts[0]}.${parts[1]}.${parts[2]}',
          );

          // Prefer primary Wi-Fi / Ethernet interfaces on macOS & Linux.
          if (nameLower == 'en0' ||
              nameLower == 'wlan0' ||
              nameLower == 'en1' ||
              nameLower == 'eth0') {
            return candidate;
          }
          fallback ??= candidate;
        }
      }
      return fallback;
    } catch (_) {
      return null;
    }
  }

  static bool _isPrivateIpv4(String ip) {
    final parts = ip.split('.');
    if (parts.length != 4) return false;
    final a = int.tryParse(parts[0]);
    final b = int.tryParse(parts[1]);
    if (a == null || b == null) return false;
    if (a == 192 && b == 168) return true;
    if (a == 10) return true;
    if (a == 172 && b >= 16 && b <= 31) return true;
    return false;
  }

  /// Sends lightweight non-blocking UDP probes to `.1`..`.254` so the OS kernel
  /// populates its ARP table in under ~1.2 seconds without spawning 254 processes.
  static Future<void> _fastSubnetWakeSweep(
    String subnetPrefix,
    String hostIp,
  ) async {
    RawDatagramSocket? udpSocket;
    try {
      udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      final payload = <int>[0x00, 0x01];
      for (var host = 1; host <= 254; host++) {
        final targetIp = '$subnetPrefix.$host';
        if (targetIp == hostIp) continue;
        try {
          // Sending a tiny UDP datagram to port 9 (discard) triggers immediate kernel ARP resolution.
          udpSocket.send(payload, InternetAddress(targetIp), 9);
        } catch (_) {
          // Ignore individual send failures
        }
        // Small micro-yield every 32 packets to avoid kernel buffer drops.
        if (host % 32 == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 18));
        }
      }

      // Also ping the gateway (.1) and a quick mDNS multicast probe for extra wake-up.
      await Future.wait([
        _quickPingLatency('$subnetPrefix.1'),
        Future<void>.delayed(const Duration(milliseconds: 480)),
      ]);
    } catch (_) {
      // Even if UDP bind is restricted, existing ARP entries are still readable.
    } finally {
      udpSocket?.close();
    }
  }

  /// Collects local Bonjour/mDNS device hints on macOS (`dns-sd`) with a strict 850ms timeout.
  static Future<List<String>> _collectBonjourHints() async {
    if (!Platform.isMacOS) return const [];
    final hints = <String>[];
    try {
      final proc = await Process.start('dns-sd', [
        '-B',
        '_companion-link._tcp',
        'local.',
      ]);
      final sub = proc.stdout.transform(const SystemEncoding().decoder).listen((
        chunk,
      ) {
        for (final line in chunk.split('\n')) {
          final trimmed = line.trim();
          if (trimmed.contains('_companion-link._tcp.')) {
            final parts = trimmed.split(RegExp(r'\s+'));
            if (parts.length >= 7) {
              hints.add(parts.sublist(6).join(' '));
            }
          }
        }
      });
      await Future<void>.delayed(const Duration(milliseconds: 700));
      proc.kill();
      await sub.cancel();
    } catch (_) {
      // Ignore if dns-sd is unavailable
    }
    return hints;
  }

  static Future<String> _detectHostMacAddress(String interfaceName) async {
    try {
      final result = await Process.run('ifconfig', [
        interfaceName,
      ]).timeout(const Duration(milliseconds: 500));
      if (result.exitCode == 0) {
        final out = result.stdout.toString();
        final match = RegExp(
          r'ether\s+([0-9a-fA-F:]{11,17})',
        ).firstMatch(out);
        if (match != null) {
          return _normalizeMac(match.group(1)!);
        }
      }
    } catch (_) {
      // Fallback below
    }
    return 'HOST:LOCAL:NIC';
  }

  static Future<List<_ArpEntry>> _readArpTable(String subnetPrefix) async {
    final entries = <_ArpEntry>[];
    try {
      final result = await Process.run('arp', [
        '-a',
      ]).timeout(const Duration(seconds: 2));
      if (result.exitCode != 0) return entries;

      final lines = result.stdout.toString().split('\n');
      final arpRegex = RegExp(
        r'^(\S+)\s+\((\d+\.\d+\.\d+\.\d+)\)\s+at\s+([0-9a-fA-F:]+|\(incomplete\))(?:\s+on\s+(\S+))?',
      );

      for (final line in lines) {
        final match = arpRegex.firstMatch(line.trim());
        if (match == null) continue;
        final rawHost = match.group(1)!;
        final ip = match.group(2)!;
        final rawMac = match.group(3)!;
        final iface = match.group(4);

        if (!ip.startsWith('$subnetPrefix.')) continue;
        if (rawMac == '(incomplete)' ||
            rawMac == 'ff:ff:ff:ff:ff:ff' ||
            ip.endsWith('.255') ||
            ip.endsWith('.0')) {
          continue;
        }

        entries.add(
          _ArpEntry(
            ip: ip,
            mac: _normalizeMac(rawMac),
            arpHostname: rawHost == '?' ? null : rawHost,
            iface: iface,
          ),
        );
      }
    } catch (_) {
      // Return whatever was gathered
    }
    return entries;
  }

  static Future<DiscoveredLanHost> _enrichHost({
    required _ArpEntry entry,
    required bool isHostMachine,
    required List<String> bonjourHints,
  }) async {
    final ip = entry.ip;
    final isGateway = _lastOctet(ip) == 1;

    // Run reverse DNS, latency measurement, and quick port probes in parallel.
    final results = await Future.wait<Object?>([
      _reverseLookup(ip, entry.arpHostname),
      isHostMachine ? Future.value(1) : _quickPingLatency(ip),
      _probeOpenPorts(ip),
    ]);

    final resolvedHost = results[0] as String?;
    final latencyMs = (results[1] as int?) ?? (isHostMachine ? 1 : 6);
    final openPorts = (results[2] as List<int>?) ?? const <int>[];

    final vendor = _lookupVendorFromMac(entry.mac, isHostMachine);
    final classification = _classifyDevice(
      ip: ip,
      hostname: resolvedHost,
      vendor: vendor,
      openPorts: openPorts,
      isHostMachine: isHostMachine,
      isGateway: isGateway,
      bonjourHints: bonjourHints,
    );

    final openPortsSummary = openPorts.isEmpty
        ? 'Stealth / No open TCP ports'
        : openPorts.map((p) => _portLabels[p] ?? 'TCP $p').join(' • ');

    final risk = _evaluateRealSecurityRisk(
      openPorts: openPorts,
      isGateway: isGateway,
      isHostMachine: isHostMachine,
      vendor: vendor,
      hostname: resolvedHost,
    );

    // Estimate signal from real latency (lower RTT generally corresponds to closer/stronger link).
    final estimatedSignal = isHostMachine
        ? -32
        : (-38 - (latencyMs.clamp(1, 45) * 0.85)).round().clamp(-78, -34);

    // Estimate link capacity / activity indicator from device role & latency.
    final estimatedMbps = isHostMachine
        ? 340.0
        : isGateway
        ? 520.0
        : double.parse(
            ((openPorts.length * 14.5) + (latencyMs <= 5 ? 48.0 : 16.5))
                .toStringAsFixed(1),
          );

    return DiscoveredLanHost(
      deviceKey: 'live_${entry.mac.replaceAll(':', '').toLowerCase()}_$ip',
      name: classification.displayName,
      deviceType: classification.deviceType,
      room: classification.room,
      ipAddress: ip,
      macAddress: entry.mac,
      vendor: vendor,
      latencyMs: latencyMs,
      estimatedSignalDbm: estimatedSignal,
      estimatedBandwidthMbps: estimatedMbps,
      openPorts: openPorts,
      openPortsSummary: openPortsSummary,
      threatScore: risk.score,
      statusNote: risk.note,
      isHostMachine: isHostMachine,
      isGateway: isGateway,
    );
  }

  static Future<String?> _reverseLookup(String ip, String? arpHost) async {
    try {
      final rev = await InternetAddress(
        ip,
      ).reverse().timeout(const Duration(milliseconds: 350));
      if (rev.host.isNotEmpty && rev.host != ip) {
        return rev.host.replaceAll(RegExp(r'\.local\.?$'), '');
      }
    } catch (_) {
      // Fallback to ARP hostname
    }
    if (arpHost != null && arpHost.isNotEmpty && arpHost != '?') {
      return arpHost.replaceAll(RegExp(r'\.local\.?$'), '');
    }
    return null;
  }

  static Future<int?> _quickPingLatency(String ip) async {
    try {
      final args = Platform.isMacOS
          ? ['-c', '1', '-W', '250', ip]
          : ['-c', '1', '-W', '1', ip];
      final result = await Process.run(
        'ping',
        args,
      ).timeout(const Duration(milliseconds: 500));
      if (result.exitCode == 0) {
        final match = RegExp(
          r'time[=<](\d+(?:\.\d+)?)\s*ms',
        ).firstMatch(result.stdout.toString());
        if (match != null) {
          final parsed = double.tryParse(match.group(1)!);
          if (parsed != null) return parsed.round().clamp(1, 999);
        }
      }
    } catch (_) {
      // Ignore timeout
    }
    return null;
  }

  static Future<List<int>> _probeOpenPorts(String ip) async {
    final checks = await Future.wait(
      _targetPorts.map((port) async {
        Socket? sock;
        try {
          sock = await Socket.connect(
            ip,
            port,
            timeout: const Duration(milliseconds: 220),
          );
          return port;
        } catch (_) {
          return null;
        } finally {
          sock?.destroy();
        }
      }),
    );
    return checks.whereType<int>().toList()..sort();
  }

  static String _normalizeMac(String raw) {
    final parts = raw.split(':');
    if (parts.length != 6) return raw.toUpperCase();
    return parts.map((p) => p.padLeft(2, '0').toUpperCase()).join(':');
  }

  static int _lastOctet(String ip) {
    final parts = ip.split('.');
    return parts.length == 4 ? (int.tryParse(parts[3]) ?? 255) : 255;
  }

  static bool _isLocallyAdministeredMac(String mac) {
    final parts = mac.split(':');
    if (parts.isEmpty || parts.first.length < 2) return false;
    final firstByte = int.tryParse(parts.first, radix: 16);
    if (firstByte == null) return false;
    return (firstByte & 0x02) != 0;
  }

  static String _lookupVendorFromMac(String mac, bool isHostMachine) {
    if (isHostMachine && Platform.isMacOS) {
      return 'Apple Inc. • Host Mac';
    }
    final prefix = mac.length >= 8 ? mac.substring(0, 8).toUpperCase() : '';
    const ouiTable = <String, String>{
      'A4:83:E7': 'Apple Inc.',
      'F0:18:98': 'Apple Inc.',
      'BC:D0:74': 'Apple Inc.',
      '98:01:A7': 'Apple Inc.',
      '3C:06:30': 'Apple Inc.',
      'DC:A9:04': 'Apple Inc.',
      'F4:5C:89': 'Apple Inc.',
      'AC:BC:32': 'Apple Inc.',
      '78:4F:43': 'Apple Inc.',
      '28:CF:E9': 'Apple Inc.',
      '88:66:5A': 'Apple Inc.',
      '14:7D:DA': 'Apple Inc.',
      '60:03:08': 'Apple Inc.',
      '7C:D9:5C': 'Google Inc.',
      'F4:F5:D8': 'Google Nest',
      '3C:5A:B4': 'Google Inc.',
      'D8:6C:63': 'Google Inc.',
      '50:EC:50': 'Xiaomi / Roborock',
      '78:11:DC': 'Xiaomi IoT',
      '64:90:C1': 'Xiaomi / Roborock',
      'B0:4E:26': 'TP-Link',
      '50:C7:BF': 'TP-Link',
      'C0:06:C3': 'TP-Link',
      'E4:8D:8C': 'MikroTik',
      '74:83:C2': 'Ubiquiti UniFi',
      'FC:EC:DA': 'Ubiquiti UniFi',
      '80:2A:A8': 'Ubiquiti UniFi',
      '00:11:32': 'Synology NAS',
      'B8:27:EB': 'Raspberry Pi',
      'DC:A6:32': 'Raspberry Pi',
      'E4:5F:01': 'Raspberry Pi',
      '34:CE:00': 'Xiaomi IoT',
      '38:F7:3D': 'Smart IoT / Camera',
      '24:62:AB': 'Espressif IoT',
      'A4:CF:12': 'Espressif IoT',
      '70:B3:D5': 'IEEE IoT Device',
      '54:2A:1B': 'Sonos Audio',
      '00:0E:58': 'Sonos Audio',
      'A8:66:7F': 'Apple Inc.',
      'C8:2A:14': 'Apple Inc.',
      '04:D6:AA': 'Samsung Electronics',
      '5C:F6:DC': 'Samsung Electronics',
      'FC:A1:3E': 'Samsung Electronics',
      '40:B0:34': 'HP Inc.',
      '00:1B:63': 'Apple Inc.',
      '18:B4:30': 'Nest Labs',
      '44:07:0B': 'Google Inc.',
      'CC:40:D0': 'Netgear',
      'A0:40:A0': 'Netgear',
      '2C:FD:A1': 'ASUS Router',
      '04:D4:C4': 'ASUS Network',
      '9C:5C:8E': 'ASUS Network',
      'C4:AD:34': 'RouterBoard / Gateway',
      '68:FF:7B': 'TP-Link',
      '00:17:88': 'Philips Hue',
      'EC:B5:FA': 'Philips Hue',
      'D0:73:D5': 'LIFX Smart Light',
    };

    if (ouiTable.containsKey(prefix)) {
      return ouiTable[prefix]!;
    }
    if (_isLocallyAdministeredMac(mac)) {
      return 'Private Wi-Fi MAC (iOS / Android)';
    }
    return 'LAN Node ($prefix)';
  }

  static _DeviceClassification _classifyDevice({
    required String ip,
    required String? hostname,
    required String vendor,
    required List<int> openPorts,
    required bool isHostMachine,
    required bool isGateway,
    required List<String> bonjourHints,
  }) {
    final lowerHost = (hostname ?? '').toLowerCase();
    final lowerVendor = vendor.toLowerCase();

    if (isHostMachine) {
      final cleanName = Platform.localHostname.replaceAll(
        RegExp(r'\.local$'),
        '',
      );
      return _DeviceClassification(
        displayName: cleanName.isNotEmpty
            ? '$cleanName (This Mac)'
            : 'Host Mac',
        deviceType: 'macbook',
        room: 'Local Host',
      );
    }

    if (isGateway || openPorts.contains(53)) {
      return _DeviceClassification(
        displayName: hostname != null && hostname.isNotEmpty
            ? '$hostname (Gateway)'
            : 'Apartment Router Gateway',
        deviceType: 'router',
        room: 'Network Core',
      );
    }

    if (lowerHost.contains('watch')) {
      return _DeviceClassification(
        displayName: hostname ?? 'Apple Watch',
        deviceType: 'watch',
        room: 'Personal Wearable',
      );
    }

    if (lowerHost.contains('iphone') || lowerHost.contains('ipad')) {
      return _DeviceClassification(
        displayName: hostname ?? 'iPhone',
        deviceType: 'iphone',
        room: 'Wi-Fi Client',
      );
    }

    if (lowerHost.contains('macbook') ||
        lowerHost.contains('imac') ||
        lowerHost.contains('mac-')) {
      return _DeviceClassification(
        displayName: hostname ?? 'Mac Workstation',
        deviceType: 'macbook',
        room: 'Workstation',
      );
    }

    if (lowerHost.contains('apple-tv') ||
        lowerHost.contains('appletv') ||
        lowerHost.contains('tv') ||
        lowerHost.contains('chromecast') ||
        (openPorts.contains(7000) && lowerVendor.contains('apple'))) {
      return _DeviceClassification(
        displayName: hostname ?? 'Smart TV / AirPlay Hub',
        deviceType: 'tv',
        room: 'Living Room',
      );
    }

    if (openPorts.contains(554) ||
        lowerHost.contains('cam') ||
        lowerHost.contains('camera') ||
        lowerVendor.contains('camera')) {
      return _DeviceClassification(
        displayName: hostname ?? 'IP Smart Camera',
        deviceType: 'camera',
        room: 'Security Zone',
      );
    }

    if (lowerHost.contains('roborock') ||
        lowerHost.contains('vacuum') ||
        lowerHost.contains('roomba') ||
        lowerVendor.contains('roborock')) {
      return _DeviceClassification(
        displayName: hostname ?? 'Robot Vacuum IoT',
        deviceType: 'vacuum',
        room: 'Smart Home IoT',
      );
    }

    if (lowerHost.contains('android') ||
        lowerHost.contains('pixel') ||
        lowerHost.contains('galaxy') ||
        lowerVendor.contains('google') ||
        lowerVendor.contains('samsung') ||
        lowerVendor.contains('private wi-fi mac')) {
      final fallbackName = lowerVendor.contains('private wi-fi mac')
          ? 'Mobile Device (${ip.split('.').last})'
          : (hostname ?? 'Android / Mobile Device');
      return _DeviceClassification(
        displayName: hostname ?? fallbackName,
        deviceType: lowerVendor.contains('apple') ? 'iphone' : 'android_guest',
        room: 'Wi-Fi Client',
      );
    }

    // Check if any Bonjour companion-link hint looks like a nearby Apple device
    if (lowerVendor.contains('apple') && bonjourHints.isNotEmpty) {
      return _DeviceClassification(
        displayName: hostname ?? 'Apple Device (.${ip.split('.').last})',
        deviceType: 'iphone',
        room: 'Apple Ecosystem',
      );
    }

    return _DeviceClassification(
      displayName: hostname ?? 'LAN Device (.${ip.split('.').last})',
      deviceType: 'router',
      room: 'Local Subnet',
    );
  }

  static _RiskEvaluation _evaluateRealSecurityRisk({
    required List<int> openPorts,
    required bool isGateway,
    required bool isHostMachine,
    required String vendor,
    required String? hostname,
  }) {
    if (openPorts.contains(554)) {
      return const _RiskEvaluation(
        score: 86,
        note: 'CRITICAL • Unencrypted RTSP (554) stream port open on LAN',
      );
    }

    if (!isHostMachine && openPorts.contains(22) && openPorts.contains(80)) {
      return const _RiskEvaluation(
        score: 68,
        note: 'WARNING • Both SSH (22) and unencrypted HTTP (80) exposed',
      );
    }

    if (!isHostMachine && !isGateway && openPorts.contains(8080)) {
      return const _RiskEvaluation(
        score: 62,
        note: 'WARNING • Unencrypted HTTP-Alt (8080) service reachable on LAN',
      );
    }

    if (!isHostMachine && !isGateway && openPorts.contains(22)) {
      return const _RiskEvaluation(
        score: 48,
        note: 'NOTICE • Remote SSH port 22 open on local subnet',
      );
    }

    if (!isGateway && openPorts.contains(80) && !openPorts.contains(443)) {
      return const _RiskEvaluation(
        score: 44,
        note: 'NOTICE • Plaintext HTTP (80) admin interface without HTTPS',
      );
    }

    if (isHostMachine) {
      return const _RiskEvaluation(
        score: 8,
        note: 'LOCAL HOST • Active Serverpod sentinel scanner node',
      );
    }

    if (isGateway) {
      return _RiskEvaluation(
        score: 12,
        note: openPorts.isEmpty
            ? 'GATEWAY • Primary apartment router verified'
            : 'GATEWAY • Router services active (${openPorts.join(", ")})',
      );
    }

    if (vendor.contains('Private Wi-Fi MAC') && hostname == null) {
      return const _RiskEvaluation(
        score: 26,
        note: 'Randomized Private MAC address • Stealth mobile client',
      );
    }

    return const _RiskEvaluation(
      score: 6,
      note: 'Verified LAN client • Zero exposed insecure ports',
    );
  }
}

class _DeviceClassification {
  final String displayName;
  final String deviceType;
  final String room;

  const _DeviceClassification({
    required this.displayName,
    required this.deviceType,
    required this.room,
  });
}

class _RiskEvaluation {
  final int score;
  final String note;

  const _RiskEvaluation({
    required this.score,
    required this.note,
  });
}
