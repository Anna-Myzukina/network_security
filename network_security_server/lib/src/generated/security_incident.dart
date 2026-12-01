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

abstract class SecurityIncident
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
    _is.UuidValue? ownerUserId,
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
          : _is.UuidValueJsonExtension.fromJson(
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
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isResolved']),
      detectedAt: jsonSerialization['detectedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['detectedAt']),
    );
  }

  static final t = SecurityIncidentTable();

  static const db = SecurityIncidentRepository._();

  @override
  int? id;

  _is.UuidValue? ownerUserId;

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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SecurityIncident]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SecurityIncident copyWith({
    int? id,
    _is.UuidValue? ownerUserId = const _is.$UndefinedUuidValue(),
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

  static SecurityIncidentInclude include() {
    return SecurityIncidentInclude._();
  }

  static SecurityIncidentIncludeList includeList({
    _is.WhereExpressionBuilder<SecurityIncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SecurityIncidentTable>? orderBy,
    _is.OrderByListBuilder<SecurityIncidentTable>? orderByList,
    SecurityIncidentInclude? include,
  }) {
    return SecurityIncidentIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SecurityIncident.t),
      orderByList: orderByList?.call(SecurityIncident.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SecurityIncidentImpl extends SecurityIncident {
  _SecurityIncidentImpl({
    int? id,
    _is.UuidValue? ownerUserId,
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
  @_is.useResult
  @override
  SecurityIncident copyWith({
    Object? id = _Undefined,
    _is.UuidValue? ownerUserId = const _is.$UndefinedUuidValue(),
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
      ownerUserId: ownerUserId is _is.UndefinedSentinel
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

class SecurityIncidentUpdateTable
    extends _is.UpdateTable<SecurityIncidentTable> {
  SecurityIncidentUpdateTable(super.table);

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

  _is.ColumnValue<int, int> deviceId(int value) => _is.ColumnValue(
    table.deviceId,
    value,
  );

  _is.ColumnValue<String, String> deviceName(String value) => _is.ColumnValue(
    table.deviceName,
    value,
  );

  _is.ColumnValue<String, String> ipAddress(String value) => _is.ColumnValue(
    table.ipAddress,
    value,
  );

  _is.ColumnValue<String, String> severity(String value) => _is.ColumnValue(
    table.severity,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> summary(String value) => _is.ColumnValue(
    table.summary,
    value,
  );

  _is.ColumnValue<String, String> recommendedAction(String value) =>
      _is.ColumnValue(
        table.recommendedAction,
        value,
      );

  _is.ColumnValue<bool, bool> isResolved(bool value) => _is.ColumnValue(
    table.isResolved,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> detectedAt(DateTime value) =>
      _is.ColumnValue(
        table.detectedAt,
        value,
      );
}

class SecurityIncidentTable extends _is.Table<int?> {
  SecurityIncidentTable({super.tableRelation})
    : super(tableName: 'security_incident') {
    updateTable = SecurityIncidentUpdateTable(this);
    ownerUserId = _is.ColumnUuid(
      'ownerUserId',
      this,
    );
    scanMode = _is.ColumnString(
      'scanMode',
      this,
      hasDefault: true,
    );
    deviceId = _is.ColumnInt(
      'deviceId',
      this,
    );
    deviceName = _is.ColumnString(
      'deviceName',
      this,
    );
    ipAddress = _is.ColumnString(
      'ipAddress',
      this,
    );
    severity = _is.ColumnString(
      'severity',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    summary = _is.ColumnString(
      'summary',
      this,
    );
    recommendedAction = _is.ColumnString(
      'recommendedAction',
      this,
    );
    isResolved = _is.ColumnBool(
      'isResolved',
      this,
      hasDefault: true,
    );
    detectedAt = _is.ColumnDateTime(
      'detectedAt',
      this,
      hasDefault: true,
    );
  }

  late final SecurityIncidentUpdateTable updateTable;

  late final _is.ColumnUuid ownerUserId;

  late final _is.ColumnString scanMode;

  late final _is.ColumnInt deviceId;

  late final _is.ColumnString deviceName;

  late final _is.ColumnString ipAddress;

  late final _is.ColumnString severity;

  late final _is.ColumnString title;

  late final _is.ColumnString summary;

  late final _is.ColumnString recommendedAction;

  late final _is.ColumnBool isResolved;

  late final _is.ColumnDateTime detectedAt;

  @override
  List<_is.Column> get columns => [
    id,
    ownerUserId,
    scanMode,
    deviceId,
    deviceName,
    ipAddress,
    severity,
    title,
    summary,
    recommendedAction,
    isResolved,
    detectedAt,
  ];
}

class SecurityIncidentInclude extends _is.IncludeObject {
  SecurityIncidentInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => SecurityIncident.t;
}

class SecurityIncidentIncludeList extends _is.IncludeList {
  SecurityIncidentIncludeList._({
    _is.WhereExpressionBuilder<SecurityIncidentTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SecurityIncident.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SecurityIncident.t;
}

class SecurityIncidentRepository {
  const SecurityIncidentRepository._();

  /// Returns a list of [SecurityIncident]s matching the given query parameters.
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
  Future<List<SecurityIncident>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SecurityIncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SecurityIncidentTable>? orderBy,
    _is.OrderByListBuilder<SecurityIncidentTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SecurityIncident>(
      where: where?.call(SecurityIncident.t),
      orderBy: orderBy?.call(SecurityIncident.t),
      orderByList: orderByList?.call(SecurityIncident.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SecurityIncident]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SecurityIncident.t`.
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
  _ida.Stream<List<SecurityIncident>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SecurityIncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SecurityIncidentTable>? orderBy,
    _is.OrderByListBuilder<SecurityIncidentTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SecurityIncident>(
      where: where?.call(SecurityIncident.t),
      orderBy: orderBy?.call(SecurityIncident.t),
      orderByList: orderByList?.call(SecurityIncident.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SecurityIncident] matching the given query parameters.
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
  Future<SecurityIncident?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SecurityIncidentTable>? where,
    int? offset,
    _is.OrderByBuilder<SecurityIncidentTable>? orderBy,
    _is.OrderByListBuilder<SecurityIncidentTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SecurityIncident>(
      where: where?.call(SecurityIncident.t),
      orderBy: orderBy?.call(SecurityIncident.t),
      orderByList: orderByList?.call(SecurityIncident.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SecurityIncident] by its [id] or null if no such row exists.
  Future<SecurityIncident?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SecurityIncident>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SecurityIncident]s in the list and returns the inserted rows.
  ///
  /// The returned [SecurityIncident]s will have their `id` fields set.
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
  Future<List<SecurityIncident>> insert(
    _is.DatabaseSession session,
    List<SecurityIncident> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SecurityIncident>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SecurityIncident] and returns the inserted row.
  ///
  /// The returned [SecurityIncident] will have its `id` field set.
  Future<SecurityIncident> insertRow(
    _is.DatabaseSession session,
    SecurityIncident row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SecurityIncident>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SecurityIncident]s in the list and returns the resulting rows.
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
  /// The returned [SecurityIncident]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SecurityIncident>> upsert(
    _is.DatabaseSession session,
    List<SecurityIncident> rows, {
    required _is.ColumnSelections<SecurityIncidentTable> conflictColumns,
    _is.ColumnSelections<SecurityIncidentTable>? updateColumns,
    _is.WhereExpressionBuilder<SecurityIncidentTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SecurityIncident>(
      rows,
      conflictColumns: conflictColumns(SecurityIncident.t),
      updateColumns: updateColumns?.call(SecurityIncident.t),
      updateWhere: updateWhere?.call(SecurityIncident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SecurityIncident] and returns the resulting row.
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
  /// The returned [SecurityIncident] will have its `id` field set.
  Future<SecurityIncident?> upsertRow(
    _is.DatabaseSession session,
    SecurityIncident row, {
    required _is.ColumnSelections<SecurityIncidentTable> conflictColumns,
    _is.ColumnSelections<SecurityIncidentTable>? updateColumns,
    _is.WhereExpressionBuilder<SecurityIncidentTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SecurityIncident>(
      row,
      conflictColumns: conflictColumns(SecurityIncident.t),
      updateColumns: updateColumns?.call(SecurityIncident.t),
      updateWhere: updateWhere?.call(SecurityIncident.t),
      transaction: transaction,
    );
  }

  /// Updates all [SecurityIncident]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SecurityIncident>> update(
    _is.DatabaseSession session,
    List<SecurityIncident> rows, {
    _is.ColumnSelections<SecurityIncidentTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SecurityIncident>(
      rows,
      columns: columns?.call(SecurityIncident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SecurityIncident]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SecurityIncident> updateRow(
    _is.DatabaseSession session,
    SecurityIncident row, {
    _is.ColumnSelections<SecurityIncidentTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SecurityIncident>(
      row,
      columns: columns?.call(SecurityIncident.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SecurityIncident] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SecurityIncident?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SecurityIncidentUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SecurityIncident>(
      id,
      columnValues: columnValues(SecurityIncident.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SecurityIncident]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SecurityIncident>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SecurityIncidentUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<SecurityIncidentTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SecurityIncidentTable>? orderBy,
    _is.OrderByListBuilder<SecurityIncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SecurityIncident>(
      columnValues: columnValues(SecurityIncident.t.updateTable),
      where: where(SecurityIncident.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SecurityIncident.t),
      orderByList: orderByList?.call(SecurityIncident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SecurityIncident]s in the list and returns the deleted rows.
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
  Future<List<SecurityIncident>> delete(
    _is.DatabaseSession session,
    List<SecurityIncident> rows, {
    _is.OrderByBuilder<SecurityIncidentTable>? orderBy,
    _is.OrderByListBuilder<SecurityIncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SecurityIncident>(
      rows,
      orderBy: orderBy?.call(SecurityIncident.t),
      orderByList: orderByList?.call(SecurityIncident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SecurityIncident].
  Future<SecurityIncident> deleteRow(
    _is.DatabaseSession session,
    SecurityIncident row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SecurityIncident>(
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
  Future<List<SecurityIncident>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SecurityIncidentTable> where,
    _is.OrderByBuilder<SecurityIncidentTable>? orderBy,
    _is.OrderByListBuilder<SecurityIncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SecurityIncident>(
      where: where(SecurityIncident.t),
      orderBy: orderBy?.call(SecurityIncident.t),
      orderByList: orderByList?.call(SecurityIncident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SecurityIncidentTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SecurityIncident>(
      where: where?.call(SecurityIncident.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SecurityIncident] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SecurityIncidentTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SecurityIncident>(
      where: where(SecurityIncident.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
