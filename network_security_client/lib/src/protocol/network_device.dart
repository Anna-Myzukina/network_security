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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class NetworkDevice
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  NetworkDevice._({
    this.id,
    this.ownerUserId,
    String? scanMode,
    String? connectionType,
    this.proximityMeters,
    required this.deviceKey,
    required this.name,
    required this.deviceType,
    required this.room,
    required this.ipAddress,
    required this.macAddress,
    required this.vendor,
    required this.bandwidthMbps,
    required this.signalStrengthDbm,
    required this.latencyMs,
    required this.openPortsSummary,
    bool? isOnline,
    bool? isQuarantined,
    int? threatScore,
    required this.statusNote,
    DateTime? lastScanAt,
  }) : scanMode = scanMode ?? 'demo',
       connectionType = connectionType ?? 'wifi',
       isOnline = isOnline ?? true,
       isQuarantined = isQuarantined ?? false,
       threatScore = threatScore ?? 0,
       lastScanAt = lastScanAt ?? DateTime.now();

  factory NetworkDevice({
    int? id,
    _isc.UuidValue? ownerUserId,
    String? scanMode,
    String? connectionType,
    double? proximityMeters,
    required String deviceKey,
    required String name,
    required String deviceType,
    required String room,
    required String ipAddress,
    required String macAddress,
    required String vendor,
    required double bandwidthMbps,
    required int signalStrengthDbm,
    required int latencyMs,
    required String openPortsSummary,
    bool? isOnline,
    bool? isQuarantined,
    int? threatScore,
    required String statusNote,
    DateTime? lastScanAt,
  }) = _NetworkDeviceImpl;

  factory NetworkDevice.fromJson(Map<String, dynamic> jsonSerialization) {
    return NetworkDevice(
      id: jsonSerialization['id'] as int?,
      ownerUserId: jsonSerialization['ownerUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['ownerUserId'],
            ),
      scanMode: jsonSerialization['scanMode'] as String?,
      connectionType: jsonSerialization['connectionType'] as String?,
      proximityMeters: (jsonSerialization['proximityMeters'] as num?)
          ?.toDouble(),
      deviceKey: jsonSerialization['deviceKey'] as String,
      name: jsonSerialization['name'] as String,
      deviceType: jsonSerialization['deviceType'] as String,
      room: jsonSerialization['room'] as String,
      ipAddress: jsonSerialization['ipAddress'] as String,
      macAddress: jsonSerialization['macAddress'] as String,
      vendor: jsonSerialization['vendor'] as String,
      bandwidthMbps: (jsonSerialization['bandwidthMbps'] as num).toDouble(),
      signalStrengthDbm: jsonSerialization['signalStrengthDbm'] as int,
      latencyMs: jsonSerialization['latencyMs'] as int,
      openPortsSummary: jsonSerialization['openPortsSummary'] as String,
      isOnline: jsonSerialization['isOnline'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isOnline']),
      isQuarantined: jsonSerialization['isQuarantined'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isQuarantined']),
      threatScore: jsonSerialization['threatScore'] as int?,
      statusNote: jsonSerialization['statusNote'] as String,
      lastScanAt: jsonSerialization['lastScanAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastScanAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue? ownerUserId;

  String scanMode;

  String connectionType;

  double? proximityMeters;

  String deviceKey;

  String name;

  String deviceType;

  String room;

  String ipAddress;

  String macAddress;

  String vendor;

  double bandwidthMbps;

  int signalStrengthDbm;

  int latencyMs;

  String openPortsSummary;

  bool isOnline;

  bool isQuarantined;

  int threatScore;

  String statusNote;

  DateTime lastScanAt;

  /// Returns a shallow copy of this [NetworkDevice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  NetworkDevice copyWith({
    int? id,
    _isc.UuidValue? ownerUserId = const _isc.$UndefinedUuidValue(),
    String? scanMode,
    String? connectionType,
    double? proximityMeters,
    String? deviceKey,
    String? name,
    String? deviceType,
    String? room,
    String? ipAddress,
    String? macAddress,
    String? vendor,
    double? bandwidthMbps,
    int? signalStrengthDbm,
    int? latencyMs,
    String? openPortsSummary,
    bool? isOnline,
    bool? isQuarantined,
    int? threatScore,
    String? statusNote,
    DateTime? lastScanAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NetworkDevice',
      if (id != null) 'id': id,
      if (ownerUserId != null) 'ownerUserId': ownerUserId?.toJson(),
      'scanMode': scanMode,
      'connectionType': connectionType,
      if (proximityMeters != null) 'proximityMeters': proximityMeters,
      'deviceKey': deviceKey,
      'name': name,
      'deviceType': deviceType,
      'room': room,
      'ipAddress': ipAddress,
      'macAddress': macAddress,
      'vendor': vendor,
      'bandwidthMbps': bandwidthMbps,
      'signalStrengthDbm': signalStrengthDbm,
      'latencyMs': latencyMs,
      'openPortsSummary': openPortsSummary,
      'isOnline': isOnline,
      'isQuarantined': isQuarantined,
      'threatScore': threatScore,
      'statusNote': statusNote,
      'lastScanAt': lastScanAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'NetworkDevice',
      if (id != null) 'id': id,
      if (ownerUserId != null) 'ownerUserId': ownerUserId?.toJson(),
      'scanMode': scanMode,
      'connectionType': connectionType,
      if (proximityMeters != null) 'proximityMeters': proximityMeters,
      'deviceKey': deviceKey,
      'name': name,
      'deviceType': deviceType,
      'room': room,
      'ipAddress': ipAddress,
      'macAddress': macAddress,
      'vendor': vendor,
      'bandwidthMbps': bandwidthMbps,
      'signalStrengthDbm': signalStrengthDbm,
      'latencyMs': latencyMs,
      'openPortsSummary': openPortsSummary,
      'isOnline': isOnline,
      'isQuarantined': isQuarantined,
      'threatScore': threatScore,
      'statusNote': statusNote,
      'lastScanAt': lastScanAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NetworkDeviceImpl extends NetworkDevice {
  _NetworkDeviceImpl({
    int? id,
    _isc.UuidValue? ownerUserId,
    String? scanMode,
    String? connectionType,
    double? proximityMeters,
    required String deviceKey,
    required String name,
    required String deviceType,
    required String room,
    required String ipAddress,
    required String macAddress,
    required String vendor,
    required double bandwidthMbps,
    required int signalStrengthDbm,
    required int latencyMs,
    required String openPortsSummary,
    bool? isOnline,
    bool? isQuarantined,
    int? threatScore,
    required String statusNote,
    DateTime? lastScanAt,
  }) : super._(
         id: id,
         ownerUserId: ownerUserId,
         scanMode: scanMode,
         connectionType: connectionType,
         proximityMeters: proximityMeters,
         deviceKey: deviceKey,
         name: name,
         deviceType: deviceType,
         room: room,
         ipAddress: ipAddress,
         macAddress: macAddress,
         vendor: vendor,
         bandwidthMbps: bandwidthMbps,
         signalStrengthDbm: signalStrengthDbm,
         latencyMs: latencyMs,
         openPortsSummary: openPortsSummary,
         isOnline: isOnline,
         isQuarantined: isQuarantined,
         threatScore: threatScore,
         statusNote: statusNote,
         lastScanAt: lastScanAt,
       );

  /// Returns a shallow copy of this [NetworkDevice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  NetworkDevice copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? ownerUserId = const _isc.$UndefinedUuidValue(),
    String? scanMode,
    String? connectionType,
    Object? proximityMeters = _Undefined,
    String? deviceKey,
    String? name,
    String? deviceType,
    String? room,
    String? ipAddress,
    String? macAddress,
    String? vendor,
    double? bandwidthMbps,
    int? signalStrengthDbm,
    int? latencyMs,
    String? openPortsSummary,
    bool? isOnline,
    bool? isQuarantined,
    int? threatScore,
    String? statusNote,
    DateTime? lastScanAt,
  }) {
    return NetworkDevice(
      id: id is int? ? id : this.id,
      ownerUserId: ownerUserId is _isc.UndefinedSentinel
          ? this.ownerUserId
          : ownerUserId,
      scanMode: scanMode ?? this.scanMode,
      connectionType: connectionType ?? this.connectionType,
      proximityMeters: proximityMeters is double?
          ? proximityMeters
          : this.proximityMeters,
      deviceKey: deviceKey ?? this.deviceKey,
      name: name ?? this.name,
      deviceType: deviceType ?? this.deviceType,
      room: room ?? this.room,
      ipAddress: ipAddress ?? this.ipAddress,
      macAddress: macAddress ?? this.macAddress,
      vendor: vendor ?? this.vendor,
      bandwidthMbps: bandwidthMbps ?? this.bandwidthMbps,
      signalStrengthDbm: signalStrengthDbm ?? this.signalStrengthDbm,
      latencyMs: latencyMs ?? this.latencyMs,
      openPortsSummary: openPortsSummary ?? this.openPortsSummary,
      isOnline: isOnline ?? this.isOnline,
      isQuarantined: isQuarantined ?? this.isQuarantined,
      threatScore: threatScore ?? this.threatScore,
      statusNote: statusNote ?? this.statusNote,
      lastScanAt: lastScanAt ?? this.lastScanAt,
    );
  }
}
