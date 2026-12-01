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

abstract class A2aTask
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  A2aTask._({
    this.id,
    this.ownerUserId,
    required this.taskId,
    this.parentTaskId,
    required this.agentName,
    required this.modelUsed,
    required this.state,
    String? scanMode,
    this.targetDeviceId,
    this.targetDeviceName,
    required this.summary,
    required this.artifactJson,
    bool? requiresQuarantineApproval,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : scanMode = scanMode ?? 'live',
       requiresQuarantineApproval = requiresQuarantineApproval ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory A2aTask({
    int? id,
    _isc.UuidValue? ownerUserId,
    required String taskId,
    String? parentTaskId,
    required String agentName,
    required String modelUsed,
    required String state,
    String? scanMode,
    int? targetDeviceId,
    String? targetDeviceName,
    required String summary,
    required String artifactJson,
    bool? requiresQuarantineApproval,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _A2aTaskImpl;

  factory A2aTask.fromJson(Map<String, dynamic> jsonSerialization) {
    return A2aTask(
      id: jsonSerialization['id'] as int?,
      ownerUserId: jsonSerialization['ownerUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['ownerUserId'],
            ),
      taskId: jsonSerialization['taskId'] as String,
      parentTaskId: jsonSerialization['parentTaskId'] as String?,
      agentName: jsonSerialization['agentName'] as String,
      modelUsed: jsonSerialization['modelUsed'] as String,
      state: jsonSerialization['state'] as String,
      scanMode: jsonSerialization['scanMode'] as String?,
      targetDeviceId: jsonSerialization['targetDeviceId'] as int?,
      targetDeviceName: jsonSerialization['targetDeviceName'] as String?,
      summary: jsonSerialization['summary'] as String,
      artifactJson: jsonSerialization['artifactJson'] as String,
      requiresQuarantineApproval:
          jsonSerialization['requiresQuarantineApproval'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['requiresQuarantineApproval'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue? ownerUserId;

  String taskId;

  String? parentTaskId;

  String agentName;

  String modelUsed;

  String state;

  String scanMode;

  int? targetDeviceId;

  String? targetDeviceName;

  String summary;

  String artifactJson;

  bool requiresQuarantineApproval;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [A2aTask]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  A2aTask copyWith({
    int? id,
    _isc.UuidValue? ownerUserId = const _isc.$UndefinedUuidValue(),
    String? taskId,
    String? parentTaskId,
    String? agentName,
    String? modelUsed,
    String? state,
    String? scanMode,
    int? targetDeviceId,
    String? targetDeviceName,
    String? summary,
    String? artifactJson,
    bool? requiresQuarantineApproval,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'A2aTask',
      if (id != null) 'id': id,
      if (ownerUserId != null) 'ownerUserId': ownerUserId?.toJson(),
      'taskId': taskId,
      if (parentTaskId != null) 'parentTaskId': parentTaskId,
      'agentName': agentName,
      'modelUsed': modelUsed,
      'state': state,
      'scanMode': scanMode,
      if (targetDeviceId != null) 'targetDeviceId': targetDeviceId,
      if (targetDeviceName != null) 'targetDeviceName': targetDeviceName,
      'summary': summary,
      'artifactJson': artifactJson,
      'requiresQuarantineApproval': requiresQuarantineApproval,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'A2aTask',
      if (id != null) 'id': id,
      if (ownerUserId != null) 'ownerUserId': ownerUserId?.toJson(),
      'taskId': taskId,
      if (parentTaskId != null) 'parentTaskId': parentTaskId,
      'agentName': agentName,
      'modelUsed': modelUsed,
      'state': state,
      'scanMode': scanMode,
      if (targetDeviceId != null) 'targetDeviceId': targetDeviceId,
      if (targetDeviceName != null) 'targetDeviceName': targetDeviceName,
      'summary': summary,
      'artifactJson': artifactJson,
      'requiresQuarantineApproval': requiresQuarantineApproval,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _A2aTaskImpl extends A2aTask {
  _A2aTaskImpl({
    int? id,
    _isc.UuidValue? ownerUserId,
    required String taskId,
    String? parentTaskId,
    required String agentName,
    required String modelUsed,
    required String state,
    String? scanMode,
    int? targetDeviceId,
    String? targetDeviceName,
    required String summary,
    required String artifactJson,
    bool? requiresQuarantineApproval,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         ownerUserId: ownerUserId,
         taskId: taskId,
         parentTaskId: parentTaskId,
         agentName: agentName,
         modelUsed: modelUsed,
         state: state,
         scanMode: scanMode,
         targetDeviceId: targetDeviceId,
         targetDeviceName: targetDeviceName,
         summary: summary,
         artifactJson: artifactJson,
         requiresQuarantineApproval: requiresQuarantineApproval,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [A2aTask]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  A2aTask copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? ownerUserId = const _isc.$UndefinedUuidValue(),
    String? taskId,
    Object? parentTaskId = _Undefined,
    String? agentName,
    String? modelUsed,
    String? state,
    String? scanMode,
    Object? targetDeviceId = _Undefined,
    Object? targetDeviceName = _Undefined,
    String? summary,
    String? artifactJson,
    bool? requiresQuarantineApproval,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return A2aTask(
      id: id is int? ? id : this.id,
      ownerUserId: ownerUserId is _isc.UndefinedSentinel
          ? this.ownerUserId
          : ownerUserId,
      taskId: taskId ?? this.taskId,
      parentTaskId: parentTaskId is String? ? parentTaskId : this.parentTaskId,
      agentName: agentName ?? this.agentName,
      modelUsed: modelUsed ?? this.modelUsed,
      state: state ?? this.state,
      scanMode: scanMode ?? this.scanMode,
      targetDeviceId: targetDeviceId is int?
          ? targetDeviceId
          : this.targetDeviceId,
      targetDeviceName: targetDeviceName is String?
          ? targetDeviceName
          : this.targetDeviceName,
      summary: summary ?? this.summary,
      artifactJson: artifactJson ?? this.artifactJson,
      requiresQuarantineApproval:
          requiresQuarantineApproval ?? this.requiresQuarantineApproval,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
