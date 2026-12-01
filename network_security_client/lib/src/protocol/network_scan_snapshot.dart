/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:network_security_client/src/protocol/protocol.dart'
    as _i7htrvmo;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'network_device.dart' as _i49erg5o;
import 'security_incident.dart' as _itcp6o86;

abstract class NetworkScanSnapshot
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  NetworkScanSnapshot._({
    required this.devices,
    required this.incidents,
    required this.scannedAt,
    required this.totalBandwidthMbps,
    required this.activeThreatCount,
    required this.quarantinedCount,
    required this.scanMode,
    required this.subnetCidr,
    required this.hostIp,
    required this.scanDurationMs,
  });

  factory NetworkScanSnapshot({
    required List<_i49erg5o.NetworkDevice> devices,
    required List<_itcp6o86.SecurityIncident> incidents,
    required DateTime scannedAt,
    required double totalBandwidthMbps,
    required int activeThreatCount,
    required int quarantinedCount,
    required String scanMode,
    required String subnetCidr,
    required String hostIp,
    required int scanDurationMs,
  }) = _NetworkScanSnapshotImpl;

  factory NetworkScanSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return NetworkScanSnapshot(
      devices: _i7htrvmo.Protocol().deserialize<List<_i49erg5o.NetworkDevice>>(
        jsonSerialization['devices'],
      ),
      incidents: _i7htrvmo.Protocol()
          .deserialize<List<_itcp6o86.SecurityIncident>>(
            jsonSerialization['incidents'],
          ),
      scannedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['scannedAt'],
      ),
      totalBandwidthMbps: (jsonSerialization['totalBandwidthMbps'] as num)
          .toDouble(),
      activeThreatCount: jsonSerialization['activeThreatCount'] as int,
      quarantinedCount: jsonSerialization['quarantinedCount'] as int,
      scanMode: jsonSerialization['scanMode'] as String,
      subnetCidr: jsonSerialization['subnetCidr'] as String,
      hostIp: jsonSerialization['hostIp'] as String,
      scanDurationMs: jsonSerialization['scanDurationMs'] as int,
    );
  }

  List<_i49erg5o.NetworkDevice> devices;

  List<_itcp6o86.SecurityIncident> incidents;

  DateTime scannedAt;

  double totalBandwidthMbps;

  int activeThreatCount;

  int quarantinedCount;

  String scanMode;

  String subnetCidr;

  String hostIp;

  int scanDurationMs;

  /// Returns a shallow copy of this [NetworkScanSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  NetworkScanSnapshot copyWith({
    List<_i49erg5o.NetworkDevice>? devices,
    List<_itcp6o86.SecurityIncident>? incidents,
    DateTime? scannedAt,
    double? totalBandwidthMbps,
    int? activeThreatCount,
    int? quarantinedCount,
    String? scanMode,
    String? subnetCidr,
    String? hostIp,
    int? scanDurationMs,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NetworkScanSnapshot',
      'devices': devices.toJson(valueToJson: (v) => v.toJson()),
      'incidents': incidents.toJson(valueToJson: (v) => v.toJson()),
      'scannedAt': scannedAt.toJson(),
      'totalBandwidthMbps': totalBandwidthMbps,
      'activeThreatCount': activeThreatCount,
      'quarantinedCount': quarantinedCount,
      'scanMode': scanMode,
      'subnetCidr': subnetCidr,
      'hostIp': hostIp,
      'scanDurationMs': scanDurationMs,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'NetworkScanSnapshot',
      'devices': devices.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'incidents': incidents.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'scannedAt': scannedAt.toJson(),
      'totalBandwidthMbps': totalBandwidthMbps,
      'activeThreatCount': activeThreatCount,
      'quarantinedCount': quarantinedCount,
      'scanMode': scanMode,
      'subnetCidr': subnetCidr,
      'hostIp': hostIp,
      'scanDurationMs': scanDurationMs,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _NetworkScanSnapshotImpl extends NetworkScanSnapshot {
  _NetworkScanSnapshotImpl({
    required List<_i49erg5o.NetworkDevice> devices,
    required List<_itcp6o86.SecurityIncident> incidents,
    required DateTime scannedAt,
    required double totalBandwidthMbps,
    required int activeThreatCount,
    required int quarantinedCount,
    required String scanMode,
    required String subnetCidr,
    required String hostIp,
    required int scanDurationMs,
  }) : super._(
         devices: devices,
         incidents: incidents,
         scannedAt: scannedAt,
         totalBandwidthMbps: totalBandwidthMbps,
         activeThreatCount: activeThreatCount,
         quarantinedCount: quarantinedCount,
         scanMode: scanMode,
         subnetCidr: subnetCidr,
         hostIp: hostIp,
         scanDurationMs: scanDurationMs,
       );

  /// Returns a shallow copy of this [NetworkScanSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  NetworkScanSnapshot copyWith({
    List<_i49erg5o.NetworkDevice>? devices,
    List<_itcp6o86.SecurityIncident>? incidents,
    DateTime? scannedAt,
    double? totalBandwidthMbps,
    int? activeThreatCount,
    int? quarantinedCount,
    String? scanMode,
    String? subnetCidr,
    String? hostIp,
    int? scanDurationMs,
  }) {
    return NetworkScanSnapshot(
      devices: devices ?? this.devices.map((e0) => e0.copyWith()).toList(),
      incidents:
          incidents ?? this.incidents.map((e0) => e0.copyWith()).toList(),
      scannedAt: scannedAt ?? this.scannedAt,
      totalBandwidthMbps: totalBandwidthMbps ?? this.totalBandwidthMbps,
      activeThreatCount: activeThreatCount ?? this.activeThreatCount,
      quarantinedCount: quarantinedCount ?? this.quarantinedCount,
      scanMode: scanMode ?? this.scanMode,
      subnetCidr: subnetCidr ?? this.subnetCidr,
      hostIp: hostIp ?? this.hostIp,
      scanDurationMs: scanDurationMs ?? this.scanDurationMs,
    );
  }
}
