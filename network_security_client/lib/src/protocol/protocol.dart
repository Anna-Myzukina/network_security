/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:network_security_client/src/protocol/a2a_agent_card.dart'
    as _img7arv0;
import 'package:network_security_client/src/protocol/a2a_task.dart'
    as _ij21hjz4;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'a2a_agent_card.dart' as _ixw924h0;
import 'a2a_artifact.dart' as _i4znad3k;
import 'a2a_pipeline_result.dart' as _if3rxer4;
import 'a2a_task.dart' as _i0fkgf0l;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'network_device.dart' as _i49erg5o;
import 'network_scan_snapshot.dart' as _iukcrlkm;
import 'security_incident.dart' as _itcp6o86;
export 'a2a_agent_card.dart';
export 'a2a_artifact.dart';
export 'a2a_pipeline_result.dart';
export 'a2a_task.dart';
export 'greetings/greeting.dart';
export 'network_device.dart';
export 'network_scan_snapshot.dart';
export 'security_incident.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ixw924h0.A2aAgentCard>,
          _isc.getType<_i4znad3k.A2aArtifact>,
          _isc.getType<_if3rxer4.A2aPipelineResult>,
          _isc.getType<_i0fkgf0l.A2aTask>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_i49erg5o.NetworkDevice>,
          _isc.getType<_iukcrlkm.NetworkScanSnapshot>,
          _isc.getType<_itcp6o86.SecurityIncident>,
          _isc.getType<_ixw924h0.A2aAgentCard?>,
          _isc.getType<_i4znad3k.A2aArtifact?>,
          _isc.getType<_if3rxer4.A2aPipelineResult?>,
          _isc.getType<_i0fkgf0l.A2aTask?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_i49erg5o.NetworkDevice?>,
          _isc.getType<_iukcrlkm.NetworkScanSnapshot?>,
          _isc.getType<_itcp6o86.SecurityIncident?>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ixw924h0.A2aAgentCard>>,
          _isc.getType<List<_i0fkgf0l.A2aTask>>,
          _isc.getType<List<_i4znad3k.A2aArtifact>>,
          _isc.getType<List<_i49erg5o.NetworkDevice>>,
          _isc.getType<List<_itcp6o86.SecurityIncident>>,
          _isc.getType<List<_img7arv0.A2aAgentCard>>,
          _isc.getType<List<_ij21hjz4.A2aTask>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'A2aAgentCard',
          'A2aArtifact',
          'A2aPipelineResult',
          'A2aTask',
          'Greeting',
          'NetworkDevice',
          'NetworkScanSnapshot',
          'SecurityIncident',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ixw924h0.A2aAgentCard) {
      return _ixw924h0.A2aAgentCard.fromJson(data) as T;
    }
    if (t == _i4znad3k.A2aArtifact) {
      return _i4znad3k.A2aArtifact.fromJson(data) as T;
    }
    if (t == _if3rxer4.A2aPipelineResult) {
      return _if3rxer4.A2aPipelineResult.fromJson(data) as T;
    }
    if (t == _i0fkgf0l.A2aTask) {
      return _i0fkgf0l.A2aTask.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _i49erg5o.NetworkDevice) {
      return _i49erg5o.NetworkDevice.fromJson(data) as T;
    }
    if (t == _iukcrlkm.NetworkScanSnapshot) {
      return _iukcrlkm.NetworkScanSnapshot.fromJson(data) as T;
    }
    if (t == _itcp6o86.SecurityIncident) {
      return _itcp6o86.SecurityIncident.fromJson(data) as T;
    }
    if (t == _isc.getType<_ixw924h0.A2aAgentCard?>()) {
      return (data != null ? _ixw924h0.A2aAgentCard.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i4znad3k.A2aArtifact?>()) {
      return (data != null ? _i4znad3k.A2aArtifact.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_if3rxer4.A2aPipelineResult?>()) {
      return (data != null ? _if3rxer4.A2aPipelineResult.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0fkgf0l.A2aTask?>()) {
      return (data != null ? _i0fkgf0l.A2aTask.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i49erg5o.NetworkDevice?>()) {
      return (data != null ? _i49erg5o.NetworkDevice.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iukcrlkm.NetworkScanSnapshot?>()) {
      return (data != null
              ? _iukcrlkm.NetworkScanSnapshot.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_itcp6o86.SecurityIncident?>()) {
      return (data != null ? _itcp6o86.SecurityIncident.fromJson(data) : null)
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ixw924h0.A2aAgentCard>) {
      return (data as List)
              .map((e) => deserialize<_ixw924h0.A2aAgentCard>(e))
              .toList()
          as T;
    }
    if (t == List<_i0fkgf0l.A2aTask>) {
      return (data as List)
              .map((e) => deserialize<_i0fkgf0l.A2aTask>(e))
              .toList()
          as T;
    }
    if (t == List<_i4znad3k.A2aArtifact>) {
      return (data as List)
              .map((e) => deserialize<_i4znad3k.A2aArtifact>(e))
              .toList()
          as T;
    }
    if (t == List<_i49erg5o.NetworkDevice>) {
      return (data as List)
              .map((e) => deserialize<_i49erg5o.NetworkDevice>(e))
              .toList()
          as T;
    }
    if (t == List<_itcp6o86.SecurityIncident>) {
      return (data as List)
              .map((e) => deserialize<_itcp6o86.SecurityIncident>(e))
              .toList()
          as T;
    }
    if (t == List<_img7arv0.A2aAgentCard>) {
      return (data as List)
              .map((e) => deserialize<_img7arv0.A2aAgentCard>(e))
              .toList()
          as T;
    }
    if (t == List<_ij21hjz4.A2aTask>) {
      return (data as List)
              .map((e) => deserialize<_ij21hjz4.A2aTask>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ixw924h0.A2aAgentCard => 'A2aAgentCard',
      _i4znad3k.A2aArtifact => 'A2aArtifact',
      _if3rxer4.A2aPipelineResult => 'A2aPipelineResult',
      _i0fkgf0l.A2aTask => 'A2aTask',
      _izw8z7ou.Greeting => 'Greeting',
      _i49erg5o.NetworkDevice => 'NetworkDevice',
      _iukcrlkm.NetworkScanSnapshot => 'NetworkScanSnapshot',
      _itcp6o86.SecurityIncident => 'SecurityIncident',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'network_security.',
        '',
      );
    }

    switch (data) {
      case _ixw924h0.A2aAgentCard():
        return 'A2aAgentCard';
      case _i4znad3k.A2aArtifact():
        return 'A2aArtifact';
      case _if3rxer4.A2aPipelineResult():
        return 'A2aPipelineResult';
      case _i0fkgf0l.A2aTask():
        return 'A2aTask';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _i49erg5o.NetworkDevice():
        return 'NetworkDevice';
      case _iukcrlkm.NetworkScanSnapshot():
        return 'NetworkScanSnapshot';
      case _itcp6o86.SecurityIncident():
        return 'SecurityIncident';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'A2aAgentCard') {
      return deserialize<_ixw924h0.A2aAgentCard>(data['data']);
    }
    if (dataClassName == 'A2aArtifact') {
      return deserialize<_i4znad3k.A2aArtifact>(data['data']);
    }
    if (dataClassName == 'A2aPipelineResult') {
      return deserialize<_if3rxer4.A2aPipelineResult>(data['data']);
    }
    if (dataClassName == 'A2aTask') {
      return deserialize<_i0fkgf0l.A2aTask>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'NetworkDevice') {
      return deserialize<_i49erg5o.NetworkDevice>(data['data']);
    }
    if (dataClassName == 'NetworkScanSnapshot') {
      return deserialize<_iukcrlkm.NetworkScanSnapshot>(data['data']);
    }
    if (dataClassName == 'SecurityIncident') {
      return deserialize<_itcp6o86.SecurityIncident>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('network_security', this);
    _iacc.Protocol().registerHostProtocol('network_security', this);
  }

  @override
  String getModuleName() => 'network_security';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
