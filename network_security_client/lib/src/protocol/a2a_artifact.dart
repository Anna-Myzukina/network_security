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

abstract class A2aArtifact
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  A2aArtifact._({
    required this.artifactId,
    required this.name,
    required this.mimeType,
    required this.summary,
    required this.payloadJson,
    required this.createdAt,
  });

  factory A2aArtifact({
    required String artifactId,
    required String name,
    required String mimeType,
    required String summary,
    required String payloadJson,
    required DateTime createdAt,
  }) = _A2aArtifactImpl;

  factory A2aArtifact.fromJson(Map<String, dynamic> jsonSerialization) {
    return A2aArtifact(
      artifactId: jsonSerialization['artifactId'] as String,
      name: jsonSerialization['name'] as String,
      mimeType: jsonSerialization['mimeType'] as String,
      summary: jsonSerialization['summary'] as String,
      payloadJson: jsonSerialization['payloadJson'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  String artifactId;

  String name;

  String mimeType;

  String summary;

  String payloadJson;

  DateTime createdAt;

  /// Returns a shallow copy of this [A2aArtifact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  A2aArtifact copyWith({
    String? artifactId,
    String? name,
    String? mimeType,
    String? summary,
    String? payloadJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'A2aArtifact',
      'artifactId': artifactId,
      'name': name,
      'mimeType': mimeType,
      'summary': summary,
      'payloadJson': payloadJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'A2aArtifact',
      'artifactId': artifactId,
      'name': name,
      'mimeType': mimeType,
      'summary': summary,
      'payloadJson': payloadJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _A2aArtifactImpl extends A2aArtifact {
  _A2aArtifactImpl({
    required String artifactId,
    required String name,
    required String mimeType,
    required String summary,
    required String payloadJson,
    required DateTime createdAt,
  }) : super._(
         artifactId: artifactId,
         name: name,
         mimeType: mimeType,
         summary: summary,
         payloadJson: payloadJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [A2aArtifact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  A2aArtifact copyWith({
    String? artifactId,
    String? name,
    String? mimeType,
    String? summary,
    String? payloadJson,
    DateTime? createdAt,
  }) {
    return A2aArtifact(
      artifactId: artifactId ?? this.artifactId,
      name: name ?? this.name,
      mimeType: mimeType ?? this.mimeType,
      summary: summary ?? this.summary,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
