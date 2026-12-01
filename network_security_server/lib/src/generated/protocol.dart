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
import 'package:network_security_server/src/generated/a2a_agent_card.dart'
    as _iwvyo3fa;
import 'package:network_security_server/src/generated/a2a_task.dart'
    as _ip6iqb0r;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ixw924h0.A2aAgentCard>,
          _is.getType<_i4znad3k.A2aArtifact>,
          _is.getType<_if3rxer4.A2aPipelineResult>,
          _is.getType<_i0fkgf0l.A2aTask>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_i49erg5o.NetworkDevice>,
          _is.getType<_iukcrlkm.NetworkScanSnapshot>,
          _is.getType<_itcp6o86.SecurityIncident>,
          _is.getType<_ixw924h0.A2aAgentCard?>,
          _is.getType<_i4znad3k.A2aArtifact?>,
          _is.getType<_if3rxer4.A2aPipelineResult?>,
          _is.getType<_i0fkgf0l.A2aTask?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_i49erg5o.NetworkDevice?>,
          _is.getType<_iukcrlkm.NetworkScanSnapshot?>,
          _is.getType<_itcp6o86.SecurityIncident?>,
          _is.getType<List<String>>,
          _is.getType<List<_ixw924h0.A2aAgentCard>>,
          _is.getType<List<_i0fkgf0l.A2aTask>>,
          _is.getType<List<_i4znad3k.A2aArtifact>>,
          _is.getType<List<_i49erg5o.NetworkDevice>>,
          _is.getType<List<_itcp6o86.SecurityIncident>>,
          _is.getType<List<_iwvyo3fa.A2aAgentCard>>,
          _is.getType<List<_ip6iqb0r.A2aTask>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'a2a_task',
      dartName: 'A2aTask',
      schema: 'public',
      module: 'network_security',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'ownerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'taskId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'parentTaskId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'agentName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'modelUsed',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'state',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'scanMode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'live\'',
        ),
        _isp.ColumnDefinition(
          name: 'targetDeviceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'targetDeviceName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'summary',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'artifactJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'requiresQuarantineApproval',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'a2a_task_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'a2a_task_id_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'taskId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'network_device',
      dartName: 'NetworkDevice',
      schema: 'public',
      module: 'network_security',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'ownerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'scanMode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'demo\'',
        ),
        _isp.ColumnDefinition(
          name: 'connectionType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'wifi\'',
        ),
        _isp.ColumnDefinition(
          name: 'proximityMeters',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'deviceKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'deviceType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'room',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ipAddress',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'macAddress',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'vendor',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'bandwidthMbps',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'signalStrengthDbm',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'latencyMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'openPortsSummary',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isOnline',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'isQuarantined',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'threatScore',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'statusNote',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'lastScanAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'network_device_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'security_incident',
      dartName: 'SecurityIncident',
      schema: 'public',
      module: 'network_security',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'ownerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'scanMode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'demo\'',
        ),
        _isp.ColumnDefinition(
          name: 'deviceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'deviceName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ipAddress',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'severity',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'summary',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'recommendedAction',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isResolved',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'detectedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'security_incident_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'security_incident_device_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'deviceId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_ixw924h0.A2aAgentCard?>()) {
      return (data != null ? _ixw924h0.A2aAgentCard.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4znad3k.A2aArtifact?>()) {
      return (data != null ? _i4znad3k.A2aArtifact.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_if3rxer4.A2aPipelineResult?>()) {
      return (data != null ? _if3rxer4.A2aPipelineResult.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i0fkgf0l.A2aTask?>()) {
      return (data != null ? _i0fkgf0l.A2aTask.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i49erg5o.NetworkDevice?>()) {
      return (data != null ? _i49erg5o.NetworkDevice.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iukcrlkm.NetworkScanSnapshot?>()) {
      return (data != null
              ? _iukcrlkm.NetworkScanSnapshot.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_itcp6o86.SecurityIncident?>()) {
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
    if (t == List<_iwvyo3fa.A2aAgentCard>) {
      return (data as List)
              .map((e) => deserialize<_iwvyo3fa.A2aAgentCard>(e))
              .toList()
          as T;
    }
    if (t == List<_ip6iqb0r.A2aTask>) {
      return (data as List)
              .map((e) => deserialize<_ip6iqb0r.A2aTask>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('network_security', this);
    _iacs.Protocol().registerHostProtocol('network_security', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i0fkgf0l.A2aTask:
        return _i0fkgf0l.A2aTask.t;
      case _i49erg5o.NetworkDevice:
        return _i49erg5o.NetworkDevice.t;
      case _itcp6o86.SecurityIncident:
        return _itcp6o86.SecurityIncident.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
