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
import 'a2a_agent_card.dart' as _ixw924h0;
import 'a2a_artifact.dart' as _i4znad3k;
import 'a2a_task.dart' as _i0fkgf0l;
import 'network_scan_snapshot.dart' as _iukcrlkm;

abstract class A2aPipelineResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  A2aPipelineResult._({
    required this.agentCards,
    required this.tasks,
    required this.artifacts,
    required this.snapshot,
    required this.usedGemini,
    required this.statusMessage,
  });

  factory A2aPipelineResult({
    required List<_ixw924h0.A2aAgentCard> agentCards,
    required List<_i0fkgf0l.A2aTask> tasks,
    required List<_i4znad3k.A2aArtifact> artifacts,
    required _iukcrlkm.NetworkScanSnapshot snapshot,
    required bool usedGemini,
    required String statusMessage,
  }) = _A2aPipelineResultImpl;

  factory A2aPipelineResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return A2aPipelineResult(
      agentCards: _i7htrvmo.Protocol()
          .deserialize<List<_ixw924h0.A2aAgentCard>>(
            jsonSerialization['agentCards'],
          ),
      tasks: _i7htrvmo.Protocol().deserialize<List<_i0fkgf0l.A2aTask>>(
        jsonSerialization['tasks'],
      ),
      artifacts: _i7htrvmo.Protocol().deserialize<List<_i4znad3k.A2aArtifact>>(
        jsonSerialization['artifacts'],
      ),
      snapshot: _i7htrvmo.Protocol().deserialize<_iukcrlkm.NetworkScanSnapshot>(
        jsonSerialization['snapshot'],
      ),
      usedGemini: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['usedGemini'],
      ),
      statusMessage: jsonSerialization['statusMessage'] as String,
    );
  }

  List<_ixw924h0.A2aAgentCard> agentCards;

  List<_i0fkgf0l.A2aTask> tasks;

  List<_i4znad3k.A2aArtifact> artifacts;

  _iukcrlkm.NetworkScanSnapshot snapshot;

  bool usedGemini;

  String statusMessage;

  /// Returns a shallow copy of this [A2aPipelineResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  A2aPipelineResult copyWith({
    List<_ixw924h0.A2aAgentCard>? agentCards,
    List<_i0fkgf0l.A2aTask>? tasks,
    List<_i4znad3k.A2aArtifact>? artifacts,
    _iukcrlkm.NetworkScanSnapshot? snapshot,
    bool? usedGemini,
    String? statusMessage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'A2aPipelineResult',
      'agentCards': agentCards.toJson(valueToJson: (v) => v.toJson()),
      'tasks': tasks.toJson(valueToJson: (v) => v.toJson()),
      'artifacts': artifacts.toJson(valueToJson: (v) => v.toJson()),
      'snapshot': snapshot.toJson(),
      'usedGemini': usedGemini,
      'statusMessage': statusMessage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'A2aPipelineResult',
      'agentCards': agentCards.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'tasks': tasks.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'artifacts': artifacts.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'snapshot': snapshot.toJsonForProtocol(),
      'usedGemini': usedGemini,
      'statusMessage': statusMessage,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _A2aPipelineResultImpl extends A2aPipelineResult {
  _A2aPipelineResultImpl({
    required List<_ixw924h0.A2aAgentCard> agentCards,
    required List<_i0fkgf0l.A2aTask> tasks,
    required List<_i4znad3k.A2aArtifact> artifacts,
    required _iukcrlkm.NetworkScanSnapshot snapshot,
    required bool usedGemini,
    required String statusMessage,
  }) : super._(
         agentCards: agentCards,
         tasks: tasks,
         artifacts: artifacts,
         snapshot: snapshot,
         usedGemini: usedGemini,
         statusMessage: statusMessage,
       );

  /// Returns a shallow copy of this [A2aPipelineResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  A2aPipelineResult copyWith({
    List<_ixw924h0.A2aAgentCard>? agentCards,
    List<_i0fkgf0l.A2aTask>? tasks,
    List<_i4znad3k.A2aArtifact>? artifacts,
    _iukcrlkm.NetworkScanSnapshot? snapshot,
    bool? usedGemini,
    String? statusMessage,
  }) {
    return A2aPipelineResult(
      agentCards:
          agentCards ?? this.agentCards.map((e0) => e0.copyWith()).toList(),
      tasks: tasks ?? this.tasks.map((e0) => e0.copyWith()).toList(),
      artifacts:
          artifacts ?? this.artifacts.map((e0) => e0.copyWith()).toList(),
      snapshot: snapshot ?? this.snapshot.copyWith(),
      usedGemini: usedGemini ?? this.usedGemini,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}
