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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class NetworkDevice
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
    _is.UuidValue? ownerUserId,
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
          : _is.UuidValueJsonExtension.fromJson(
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
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isOnline']),
      isQuarantined: jsonSerialization['isQuarantined'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isQuarantined']),
      threatScore: jsonSerialization['threatScore'] as int?,
      statusNote: jsonSerialization['statusNote'] as String,
      lastScanAt: jsonSerialization['lastScanAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['lastScanAt']),
    );
  }

  static final t = NetworkDeviceTable();

  static const db = NetworkDeviceRepository._();

  @override
  int? id;

  _is.UuidValue? ownerUserId;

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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [NetworkDevice]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  NetworkDevice copyWith({
    int? id,
    _is.UuidValue? ownerUserId = const _is.$UndefinedUuidValue(),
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

  static NetworkDeviceInclude include() {
    return NetworkDeviceInclude._();
  }

  static NetworkDeviceIncludeList includeList({
    _is.WhereExpressionBuilder<NetworkDeviceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<NetworkDeviceTable>? orderBy,
    _is.OrderByListBuilder<NetworkDeviceTable>? orderByList,
    NetworkDeviceInclude? include,
  }) {
    return NetworkDeviceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(NetworkDevice.t),
      orderByList: orderByList?.call(NetworkDevice.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NetworkDeviceImpl extends NetworkDevice {
  _NetworkDeviceImpl({
    int? id,
    _is.UuidValue? ownerUserId,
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
  @_is.useResult
  @override
  NetworkDevice copyWith({
    Object? id = _Undefined,
    _is.UuidValue? ownerUserId = const _is.$UndefinedUuidValue(),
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
      ownerUserId: ownerUserId is _is.UndefinedSentinel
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

class NetworkDeviceUpdateTable extends _is.UpdateTable<NetworkDeviceTable> {
  NetworkDeviceUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> ownerUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.ownerUserId,
    value,
  );

  _is.ColumnValue<String, String> scanMode(String value) => _is.ColumnValue(
    table.scanMode,
    value,
  );

  _is.ColumnValue<String, String> connectionType(String value) =>
      _is.ColumnValue(
        table.connectionType,
        value,
      );

  _is.ColumnValue<double, double> proximityMeters(double? value) =>
      _is.ColumnValue(
        table.proximityMeters,
        value,
      );

  _is.ColumnValue<String, String> deviceKey(String value) => _is.ColumnValue(
    table.deviceKey,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> deviceType(String value) => _is.ColumnValue(
    table.deviceType,
    value,
  );

  _is.ColumnValue<String, String> room(String value) => _is.ColumnValue(
    table.room,
    value,
  );

  _is.ColumnValue<String, String> ipAddress(String value) => _is.ColumnValue(
    table.ipAddress,
    value,
  );

  _is.ColumnValue<String, String> macAddress(String value) => _is.ColumnValue(
    table.macAddress,
    value,
  );

  _is.ColumnValue<String, String> vendor(String value) => _is.ColumnValue(
    table.vendor,
    value,
  );

  _is.ColumnValue<double, double> bandwidthMbps(double value) =>
      _is.ColumnValue(
        table.bandwidthMbps,
        value,
      );

  _is.ColumnValue<int, int> signalStrengthDbm(int value) => _is.ColumnValue(
    table.signalStrengthDbm,
    value,
  );

  _is.ColumnValue<int, int> latencyMs(int value) => _is.ColumnValue(
    table.latencyMs,
    value,
  );

  _is.ColumnValue<String, String> openPortsSummary(String value) =>
      _is.ColumnValue(
        table.openPortsSummary,
        value,
      );

  _is.ColumnValue<bool, bool> isOnline(bool value) => _is.ColumnValue(
    table.isOnline,
    value,
  );

  _is.ColumnValue<bool, bool> isQuarantined(bool value) => _is.ColumnValue(
    table.isQuarantined,
    value,
  );

  _is.ColumnValue<int, int> threatScore(int value) => _is.ColumnValue(
    table.threatScore,
    value,
  );

  _is.ColumnValue<String, String> statusNote(String value) => _is.ColumnValue(
    table.statusNote,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastScanAt(DateTime value) =>
      _is.ColumnValue(
        table.lastScanAt,
        value,
      );
}

class NetworkDeviceTable extends _is.Table<int?> {
  NetworkDeviceTable({super.tableRelation})
    : super(tableName: 'network_device') {
    updateTable = NetworkDeviceUpdateTable(this);
    ownerUserId = _is.ColumnUuid(
      'ownerUserId',
      this,
    );
    scanMode = _is.ColumnString(
      'scanMode',
      this,
      hasDefault: true,
    );
    connectionType = _is.ColumnString(
      'connectionType',
      this,
      hasDefault: true,
    );
    proximityMeters = _is.ColumnDouble(
      'proximityMeters',
      this,
    );
    deviceKey = _is.ColumnString(
      'deviceKey',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    deviceType = _is.ColumnString(
      'deviceType',
      this,
    );
    room = _is.ColumnString(
      'room',
      this,
    );
    ipAddress = _is.ColumnString(
      'ipAddress',
      this,
    );
    macAddress = _is.ColumnString(
      'macAddress',
      this,
    );
    vendor = _is.ColumnString(
      'vendor',
      this,
    );
    bandwidthMbps = _is.ColumnDouble(
      'bandwidthMbps',
      this,
    );
    signalStrengthDbm = _is.ColumnInt(
      'signalStrengthDbm',
      this,
    );
    latencyMs = _is.ColumnInt(
      'latencyMs',
      this,
    );
    openPortsSummary = _is.ColumnString(
      'openPortsSummary',
      this,
    );
    isOnline = _is.ColumnBool(
      'isOnline',
      this,
      hasDefault: true,
    );
    isQuarantined = _is.ColumnBool(
      'isQuarantined',
      this,
      hasDefault: true,
    );
    threatScore = _is.ColumnInt(
      'threatScore',
      this,
      hasDefault: true,
    );
    statusNote = _is.ColumnString(
      'statusNote',
      this,
    );
    lastScanAt = _is.ColumnDateTime(
      'lastScanAt',
      this,
      hasDefault: true,
    );
  }

  late final NetworkDeviceUpdateTable updateTable;

  late final _is.ColumnUuid ownerUserId;

  late final _is.ColumnString scanMode;

  late final _is.ColumnString connectionType;

  late final _is.ColumnDouble proximityMeters;

  late final _is.ColumnString deviceKey;

  late final _is.ColumnString name;

  late final _is.ColumnString deviceType;

  late final _is.ColumnString room;

  late final _is.ColumnString ipAddress;

  late final _is.ColumnString macAddress;

  late final _is.ColumnString vendor;

  late final _is.ColumnDouble bandwidthMbps;

  late final _is.ColumnInt signalStrengthDbm;

  late final _is.ColumnInt latencyMs;

  late final _is.ColumnString openPortsSummary;

  late final _is.ColumnBool isOnline;

  late final _is.ColumnBool isQuarantined;

  late final _is.ColumnInt threatScore;

  late final _is.ColumnString statusNote;

  late final _is.ColumnDateTime lastScanAt;

  @override
  List<_is.Column> get columns => [
    id,
    ownerUserId,
    scanMode,
    connectionType,
    proximityMeters,
    deviceKey,
    name,
    deviceType,
    room,
    ipAddress,
    macAddress,
    vendor,
    bandwidthMbps,
    signalStrengthDbm,
    latencyMs,
    openPortsSummary,
    isOnline,
    isQuarantined,
    threatScore,
    statusNote,
    lastScanAt,
  ];
}

class NetworkDeviceInclude extends _is.IncludeObject {
  NetworkDeviceInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => NetworkDevice.t;
}

class NetworkDeviceIncludeList extends _is.IncludeList {
  NetworkDeviceIncludeList._({
    _is.WhereExpressionBuilder<NetworkDeviceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(NetworkDevice.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => NetworkDevice.t;
}

class NetworkDeviceRepository {
  const NetworkDeviceRepository._();

  /// Returns a list of [NetworkDevice]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<NetworkDevice>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<NetworkDeviceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<NetworkDeviceTable>? orderBy,
    _is.OrderByListBuilder<NetworkDeviceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<NetworkDevice>(
      where: where?.call(NetworkDevice.t),
      orderBy: orderBy?.call(NetworkDevice.t),
      orderByList: orderByList?.call(NetworkDevice.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [NetworkDevice]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `NetworkDevice.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<NetworkDevice>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<NetworkDeviceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<NetworkDeviceTable>? orderBy,
    _is.OrderByListBuilder<NetworkDeviceTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<NetworkDevice>(
      where: where?.call(NetworkDevice.t),
      orderBy: orderBy?.call(NetworkDevice.t),
      orderByList: orderByList?.call(NetworkDevice.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [NetworkDevice] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<NetworkDevice?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<NetworkDeviceTable>? where,
    int? offset,
    _is.OrderByBuilder<NetworkDeviceTable>? orderBy,
    _is.OrderByListBuilder<NetworkDeviceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<NetworkDevice>(
      where: where?.call(NetworkDevice.t),
      orderBy: orderBy?.call(NetworkDevice.t),
      orderByList: orderByList?.call(NetworkDevice.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [NetworkDevice] by its [id] or null if no such row exists.
  Future<NetworkDevice?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<NetworkDevice>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [NetworkDevice]s in the list and returns the inserted rows.
  ///
  /// The returned [NetworkDevice]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<NetworkDevice>> insert(
    _is.DatabaseSession session,
    List<NetworkDevice> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<NetworkDevice>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [NetworkDevice] and returns the inserted row.
  ///
  /// The returned [NetworkDevice] will have its `id` field set.
  Future<NetworkDevice> insertRow(
    _is.DatabaseSession session,
    NetworkDevice row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<NetworkDevice>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [NetworkDevice]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [NetworkDevice]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<NetworkDevice>> upsert(
    _is.DatabaseSession session,
    List<NetworkDevice> rows, {
    required _is.ColumnSelections<NetworkDeviceTable> conflictColumns,
    _is.ColumnSelections<NetworkDeviceTable>? updateColumns,
    _is.WhereExpressionBuilder<NetworkDeviceTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<NetworkDevice>(
      rows,
      conflictColumns: conflictColumns(NetworkDevice.t),
      updateColumns: updateColumns?.call(NetworkDevice.t),
      updateWhere: updateWhere?.call(NetworkDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [NetworkDevice] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [NetworkDevice] will have its `id` field set.
  Future<NetworkDevice?> upsertRow(
    _is.DatabaseSession session,
    NetworkDevice row, {
    required _is.ColumnSelections<NetworkDeviceTable> conflictColumns,
    _is.ColumnSelections<NetworkDeviceTable>? updateColumns,
    _is.WhereExpressionBuilder<NetworkDeviceTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<NetworkDevice>(
      row,
      conflictColumns: conflictColumns(NetworkDevice.t),
      updateColumns: updateColumns?.call(NetworkDevice.t),
      updateWhere: updateWhere?.call(NetworkDevice.t),
      transaction: transaction,
    );
  }

  /// Updates all [NetworkDevice]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<NetworkDevice>> update(
    _is.DatabaseSession session,
    List<NetworkDevice> rows, {
    _is.ColumnSelections<NetworkDeviceTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<NetworkDevice>(
      rows,
      columns: columns?.call(NetworkDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [NetworkDevice]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<NetworkDevice> updateRow(
    _is.DatabaseSession session,
    NetworkDevice row, {
    _is.ColumnSelections<NetworkDeviceTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<NetworkDevice>(
      row,
      columns: columns?.call(NetworkDevice.t),
      transaction: transaction,
    );
  }

  /// Updates a single [NetworkDevice] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<NetworkDevice?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<NetworkDeviceUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<NetworkDevice>(
      id,
      columnValues: columnValues(NetworkDevice.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [NetworkDevice]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<NetworkDevice>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<NetworkDeviceUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<NetworkDeviceTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<NetworkDeviceTable>? orderBy,
    _is.OrderByListBuilder<NetworkDeviceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<NetworkDevice>(
      columnValues: columnValues(NetworkDevice.t.updateTable),
      where: where(NetworkDevice.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(NetworkDevice.t),
      orderByList: orderByList?.call(NetworkDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [NetworkDevice]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<NetworkDevice>> delete(
    _is.DatabaseSession session,
    List<NetworkDevice> rows, {
    _is.OrderByBuilder<NetworkDeviceTable>? orderBy,
    _is.OrderByListBuilder<NetworkDeviceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<NetworkDevice>(
      rows,
      orderBy: orderBy?.call(NetworkDevice.t),
      orderByList: orderByList?.call(NetworkDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [NetworkDevice].
  Future<NetworkDevice> deleteRow(
    _is.DatabaseSession session,
    NetworkDevice row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<NetworkDevice>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<NetworkDevice>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<NetworkDeviceTable> where,
    _is.OrderByBuilder<NetworkDeviceTable>? orderBy,
    _is.OrderByListBuilder<NetworkDeviceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<NetworkDevice>(
      where: where(NetworkDevice.t),
      orderBy: orderBy?.call(NetworkDevice.t),
      orderByList: orderByList?.call(NetworkDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<NetworkDeviceTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<NetworkDevice>(
      where: where?.call(NetworkDevice.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [NetworkDevice] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<NetworkDeviceTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<NetworkDevice>(
      where: where(NetworkDevice.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
