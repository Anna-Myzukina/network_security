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

abstract class SecurityIncident
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SecurityIncident._({
    this.id,
    this.ownerUserId,
    String? scanMode,
    required this.deviceId,
    required this.deviceName,
    required this.ipAddress,
    required this.severity,
    required this.title,
    required this.summary,
    required this.recommendedAction,
    bool? isResolved,
    DateTime? detectedAt,
  }) : scanMode = scanMode ?? 'demo',
       isResolved = isResolved ?? false,
       detectedAt = detectedAt ?? DateTime.now();

  factory SecurityIncident({
    int? id,
    _isc.UuidValue? ownerUserId,
    String? scanMode,
    required int deviceId,
    required String deviceName,
    required String ipAddress,
    required String severity,
    required String title,
    required String summary,
    required String recommendedAction,
    bool? isResolved,
    DateTime? detectedAt,
  }) = _SecurityIncidentImpl;

  factory SecurityIncident.fromJson(Map<String, dynamic> jsonSerialization) {
    return SecurityIncident(
      id: jsonSerialization['id'] as int?,
      ownerUserId: jsonSerialization['ownerUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['ownerUserId'],
            ),
      scanMode: jsonSerialization['scanMode'] as String?,
      deviceId: jsonSerialization['deviceId'] as int,
      deviceName: jsonSerialization['deviceName'] as String,
      ipAddress: jsonSerialization['ipAddress'] as String,
      severity: jsonSerialization['severity'] as String,
      title: jsonSerialization['title'] as String,
      summary: jsonSerialization['summary'] as String,
      recommendedAction: jsonSerialization['recommendedAction'] as String,
      isResolved: jsonSerialization['isResolved'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isResolved']),
      detectedAt: jsonSerialization['detectedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['detectedAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue? ownerUserId;

  String scanMode;

  int deviceId;

  String deviceName;

  String ipAddress;

  String severity;

  String title;

  String summary;

  String recommendedAction;

  bool isResolved;

  DateTime detectedAt;

  /// Returns a shallow copy of this [SecurityIncident]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SecurityIncident copyWith({
    int? id,
    _isc.UuidValue? ownerUserId = const _isc.$UndefinedUuidValue(),
    String? scanMode,
    int? deviceId,
    String? deviceName,
    String? ipAddress,
    String? severity,
    String? title,
    String? summary,
    String? recommendedAction,
    bool? isResolved,
    DateTime? detectedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SecurityIncident',
      if (id != null) 'id': id,
      if (ownerUserId != null) 'ownerUserId': ownerUserId?.toJson(),
      'scanMode': scanMode,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'ipAddress': ipAddress,
      'severity': severity,
      'title': title,
      'summary': summary,
      'recommendedAction': recommendedAction,
      'isResolved': isResolved,
      'detectedAt': detectedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SecurityIncident',
      if (id != null) 'id': id,
      if (ownerUserId != null) 'ownerUserId': ownerUserId?.toJson(),
      'scanMode': scanMode,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'ipAddress': ipAddress,
      'severity': severity,
      'title': title,
      'summary': summary,
      'recommendedAction': recommendedAction,
      'isResolved': isResolved,
      'detectedAt': detectedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SecurityIncidentImpl extends SecurityIncident {
  _SecurityIncidentImpl({
    int? id,
    _isc.UuidValue? ownerUserId,
    String? scanMode,
    required int deviceId,
    required String deviceName,
    required String ipAddress,
    required String severity,
    required String title,
    required String summary,
    required String recommendedAction,
    bool? isResolved,
    DateTime? detectedAt,
  }) : super._(
         id: id,
         ownerUserId: ownerUserId,
         scanMode: scanMode,
         deviceId: deviceId,
         deviceName: deviceName,
         ipAddress: ipAddress,
         severity: severity,
         title: title,
         summary: summary,
         recommendedAction: recommendedAction,
         isResolved: isResolved,
         detectedAt: detectedAt,
       );

  /// Returns a shallow copy of this [SecurityIncident]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SecurityIncident copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? ownerUserId = const _isc.$UndefinedUuidValue(),
    String? scanMode,
    int? deviceId,
    String? deviceName,
    String? ipAddress,
    String? severity,
    String? title,
    String? summary,
    String? recommendedAction,
    bool? isResolved,
    DateTime? detectedAt,
  }) {
    return SecurityIncident(
      id: id is int? ? id : this.id,
      ownerUserId: ownerUserId is _isc.UndefinedSentinel
          ? this.ownerUserId
          : ownerUserId,
      scanMode: scanMode ?? this.scanMode,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      ipAddress: ipAddress ?? this.ipAddress,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      recommendedAction: recommendedAction ?? this.recommendedAction,
      isResolved: isResolved ?? this.isResolved,
      detectedAt: detectedAt ?? this.detectedAt,
    );
  }
}
