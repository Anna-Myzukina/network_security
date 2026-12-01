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

abstract class A2aAgentCard
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  A2aAgentCard._({
    required this.agentId,
    required this.name,
    required this.description,
    required this.version,
    required this.protocolVersion,
    required this.modelName,
    required this.supportedInterfaces,
    required this.capabilities,
    required this.skills,
  });

  factory A2aAgentCard({
    required String agentId,
    required String name,
    required String description,
    required String version,
    required String protocolVersion,
    required String modelName,
    required List<String> supportedInterfaces,
    required List<String> capabilities,
    required List<String> skills,
  }) = _A2aAgentCardImpl;

  factory A2aAgentCard.fromJson(Map<String, dynamic> jsonSerialization) {
    return A2aAgentCard(
      agentId: jsonSerialization['agentId'] as String,
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String,
      version: jsonSerialization['version'] as String,
      protocolVersion: jsonSerialization['protocolVersion'] as String,
      modelName: jsonSerialization['modelName'] as String,
      supportedInterfaces: _i7htrvmo.Protocol().deserialize<List<String>>(
        jsonSerialization['supportedInterfaces'],
      ),
      capabilities: _i7htrvmo.Protocol().deserialize<List<String>>(
        jsonSerialization['capabilities'],
      ),
      skills: _i7htrvmo.Protocol().deserialize<List<String>>(
        jsonSerialization['skills'],
      ),
    );
  }

  String agentId;

  String name;

  String description;

  String version;

  String protocolVersion;

  String modelName;

  List<String> supportedInterfaces;

  List<String> capabilities;

  List<String> skills;

  /// Returns a shallow copy of this [A2aAgentCard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  A2aAgentCard copyWith({
    String? agentId,
    String? name,
    String? description,
    String? version,
    String? protocolVersion,
    String? modelName,
    List<String>? supportedInterfaces,
    List<String>? capabilities,
    List<String>? skills,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'A2aAgentCard',
      'agentId': agentId,
      'name': name,
      'description': description,
      'version': version,
      'protocolVersion': protocolVersion,
      'modelName': modelName,
      'supportedInterfaces': supportedInterfaces.toJson(),
      'capabilities': capabilities.toJson(),
      'skills': skills.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'A2aAgentCard',
      'agentId': agentId,
      'name': name,
      'description': description,
      'version': version,
      'protocolVersion': protocolVersion,
      'modelName': modelName,
      'supportedInterfaces': supportedInterfaces.toJson(),
      'capabilities': capabilities.toJson(),
      'skills': skills.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _A2aAgentCardImpl extends A2aAgentCard {
  _A2aAgentCardImpl({
    required String agentId,
    required String name,
    required String description,
    required String version,
    required String protocolVersion,
    required String modelName,
    required List<String> supportedInterfaces,
    required List<String> capabilities,
    required List<String> skills,
  }) : super._(
         agentId: agentId,
         name: name,
         description: description,
         version: version,
         protocolVersion: protocolVersion,
         modelName: modelName,
         supportedInterfaces: supportedInterfaces,
         capabilities: capabilities,
         skills: skills,
       );

  /// Returns a shallow copy of this [A2aAgentCard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  A2aAgentCard copyWith({
    String? agentId,
    String? name,
    String? description,
    String? version,
    String? protocolVersion,
    String? modelName,
    List<String>? supportedInterfaces,
    List<String>? capabilities,
    List<String>? skills,
  }) {
    return A2aAgentCard(
      agentId: agentId ?? this.agentId,
      name: name ?? this.name,
      description: description ?? this.description,
      version: version ?? this.version,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      modelName: modelName ?? this.modelName,
      supportedInterfaces:
          supportedInterfaces ??
          this.supportedInterfaces.map((e0) => e0).toList(),
      capabilities: capabilities ?? this.capabilities.map((e0) => e0).toList(),
      skills: skills ?? this.skills.map((e0) => e0).toList(),
    );
  }
}
