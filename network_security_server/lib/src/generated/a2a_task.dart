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

abstract class A2aTask
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
    _is.UuidValue? ownerUserId,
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
          : _is.UuidValueJsonExtension.fromJson(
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
          : _is.BoolJsonExtension.fromJson(
              jsonSerialization['requiresQuarantineApproval'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = A2aTaskTable();

  static const db = A2aTaskRepository._();

  @override
  int? id;

  _is.UuidValue? ownerUserId;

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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [A2aTask]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  A2aTask copyWith({
    int? id,
    _is.UuidValue? ownerUserId = const _is.$UndefinedUuidValue(),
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

  static A2aTaskInclude include() {
    return A2aTaskInclude._();
  }

  static A2aTaskIncludeList includeList({
    _is.WhereExpressionBuilder<A2aTaskTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<A2aTaskTable>? orderBy,
    _is.OrderByListBuilder<A2aTaskTable>? orderByList,
    A2aTaskInclude? include,
  }) {
    return A2aTaskIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(A2aTask.t),
      orderByList: orderByList?.call(A2aTask.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _A2aTaskImpl extends A2aTask {
  _A2aTaskImpl({
    int? id,
    _is.UuidValue? ownerUserId,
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
  @_is.useResult
  @override
  A2aTask copyWith({
    Object? id = _Undefined,
    _is.UuidValue? ownerUserId = const _is.$UndefinedUuidValue(),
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
      ownerUserId: ownerUserId is _is.UndefinedSentinel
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

class A2aTaskUpdateTable extends _is.UpdateTable<A2aTaskTable> {
  A2aTaskUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> ownerUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.ownerUserId,
    value,
  );

  _is.ColumnValue<String, String> taskId(String value) => _is.ColumnValue(
    table.taskId,
    value,
  );

  _is.ColumnValue<String, String> parentTaskId(String? value) =>
      _is.ColumnValue(
        table.parentTaskId,
        value,
      );

  _is.ColumnValue<String, String> agentName(String value) => _is.ColumnValue(
    table.agentName,
    value,
  );

  _is.ColumnValue<String, String> modelUsed(String value) => _is.ColumnValue(
    table.modelUsed,
    value,
  );

  _is.ColumnValue<String, String> state(String value) => _is.ColumnValue(
    table.state,
    value,
  );

  _is.ColumnValue<String, String> scanMode(String value) => _is.ColumnValue(
    table.scanMode,
    value,
  );

  _is.ColumnValue<int, int> targetDeviceId(int? value) => _is.ColumnValue(
    table.targetDeviceId,
    value,
  );

  _is.ColumnValue<String, String> targetDeviceName(String? value) =>
      _is.ColumnValue(
        table.targetDeviceName,
        value,
      );

  _is.ColumnValue<String, String> summary(String value) => _is.ColumnValue(
    table.summary,
    value,
  );

  _is.ColumnValue<String, String> artifactJson(String value) => _is.ColumnValue(
    table.artifactJson,
    value,
  );

  _is.ColumnValue<bool, bool> requiresQuarantineApproval(bool value) =>
      _is.ColumnValue(
        table.requiresQuarantineApproval,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class A2aTaskTable extends _is.Table<int?> {
  A2aTaskTable({super.tableRelation}) : super(tableName: 'a2a_task') {
    updateTable = A2aTaskUpdateTable(this);
    ownerUserId = _is.ColumnUuid(
      'ownerUserId',
      this,
    );
    taskId = _is.ColumnString(
      'taskId',
      this,
    );
    parentTaskId = _is.ColumnString(
      'parentTaskId',
      this,
    );
    agentName = _is.ColumnString(
      'agentName',
      this,
    );
    modelUsed = _is.ColumnString(
      'modelUsed',
      this,
    );
    state = _is.ColumnString(
      'state',
      this,
    );
    scanMode = _is.ColumnString(
      'scanMode',
      this,
      hasDefault: true,
    );
    targetDeviceId = _is.ColumnInt(
      'targetDeviceId',
      this,
    );
    targetDeviceName = _is.ColumnString(
      'targetDeviceName',
      this,
    );
    summary = _is.ColumnString(
      'summary',
      this,
    );
    artifactJson = _is.ColumnString(
      'artifactJson',
      this,
    );
    requiresQuarantineApproval = _is.ColumnBool(
      'requiresQuarantineApproval',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final A2aTaskUpdateTable updateTable;

  late final _is.ColumnUuid ownerUserId;

  late final _is.ColumnString taskId;

  late final _is.ColumnString parentTaskId;

  late final _is.ColumnString agentName;

  late final _is.ColumnString modelUsed;

  late final _is.ColumnString state;

  late final _is.ColumnString scanMode;

  late final _is.ColumnInt targetDeviceId;

  late final _is.ColumnString targetDeviceName;

  late final _is.ColumnString summary;

  late final _is.ColumnString artifactJson;

  late final _is.ColumnBool requiresQuarantineApproval;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    ownerUserId,
    taskId,
    parentTaskId,
    agentName,
    modelUsed,
    state,
    scanMode,
    targetDeviceId,
    targetDeviceName,
    summary,
    artifactJson,
    requiresQuarantineApproval,
    createdAt,
    updatedAt,
  ];
}

class A2aTaskInclude extends _is.IncludeObject {
  A2aTaskInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => A2aTask.t;
}

class A2aTaskIncludeList extends _is.IncludeList {
  A2aTaskIncludeList._({
    _is.WhereExpressionBuilder<A2aTaskTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(A2aTask.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => A2aTask.t;
}

class A2aTaskRepository {
  const A2aTaskRepository._();

  /// Returns a list of [A2aTask]s matching the given query parameters.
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
  Future<List<A2aTask>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<A2aTaskTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<A2aTaskTable>? orderBy,
    _is.OrderByListBuilder<A2aTaskTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<A2aTask>(
      where: where?.call(A2aTask.t),
      orderBy: orderBy?.call(A2aTask.t),
      orderByList: orderByList?.call(A2aTask.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [A2aTask]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `A2aTask.t`.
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
  _ida.Stream<List<A2aTask>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<A2aTaskTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<A2aTaskTable>? orderBy,
    _is.OrderByListBuilder<A2aTaskTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<A2aTask>(
      where: where?.call(A2aTask.t),
      orderBy: orderBy?.call(A2aTask.t),
      orderByList: orderByList?.call(A2aTask.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [A2aTask] matching the given query parameters.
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
  Future<A2aTask?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<A2aTaskTable>? where,
    int? offset,
    _is.OrderByBuilder<A2aTaskTable>? orderBy,
    _is.OrderByListBuilder<A2aTaskTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<A2aTask>(
      where: where?.call(A2aTask.t),
      orderBy: orderBy?.call(A2aTask.t),
      orderByList: orderByList?.call(A2aTask.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [A2aTask] by its [id] or null if no such row exists.
  Future<A2aTask?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<A2aTask>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [A2aTask]s in the list and returns the inserted rows.
  ///
  /// The returned [A2aTask]s will have their `id` fields set.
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
  Future<List<A2aTask>> insert(
    _is.DatabaseSession session,
    List<A2aTask> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<A2aTask>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [A2aTask] and returns the inserted row.
  ///
  /// The returned [A2aTask] will have its `id` field set.
  Future<A2aTask> insertRow(
    _is.DatabaseSession session,
    A2aTask row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<A2aTask>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [A2aTask]s in the list and returns the resulting rows.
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
  /// The returned [A2aTask]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<A2aTask>> upsert(
    _is.DatabaseSession session,
    List<A2aTask> rows, {
    required _is.ColumnSelections<A2aTaskTable> conflictColumns,
    _is.ColumnSelections<A2aTaskTable>? updateColumns,
    _is.WhereExpressionBuilder<A2aTaskTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<A2aTask>(
      rows,
      conflictColumns: conflictColumns(A2aTask.t),
      updateColumns: updateColumns?.call(A2aTask.t),
      updateWhere: updateWhere?.call(A2aTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [A2aTask] and returns the resulting row.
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
  /// The returned [A2aTask] will have its `id` field set.
  Future<A2aTask?> upsertRow(
    _is.DatabaseSession session,
    A2aTask row, {
    required _is.ColumnSelections<A2aTaskTable> conflictColumns,
    _is.ColumnSelections<A2aTaskTable>? updateColumns,
    _is.WhereExpressionBuilder<A2aTaskTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<A2aTask>(
      row,
      conflictColumns: conflictColumns(A2aTask.t),
      updateColumns: updateColumns?.call(A2aTask.t),
      updateWhere: updateWhere?.call(A2aTask.t),
      transaction: transaction,
    );
  }

  /// Updates all [A2aTask]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<A2aTask>> update(
    _is.DatabaseSession session,
    List<A2aTask> rows, {
    _is.ColumnSelections<A2aTaskTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<A2aTask>(
      rows,
      columns: columns?.call(A2aTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [A2aTask]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<A2aTask> updateRow(
    _is.DatabaseSession session,
    A2aTask row, {
    _is.ColumnSelections<A2aTaskTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<A2aTask>(
      row,
      columns: columns?.call(A2aTask.t),
      transaction: transaction,
    );
  }

  /// Updates a single [A2aTask] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<A2aTask?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<A2aTaskUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<A2aTask>(
      id,
      columnValues: columnValues(A2aTask.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [A2aTask]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<A2aTask>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<A2aTaskUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<A2aTaskTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<A2aTaskTable>? orderBy,
    _is.OrderByListBuilder<A2aTaskTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<A2aTask>(
      columnValues: columnValues(A2aTask.t.updateTable),
      where: where(A2aTask.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(A2aTask.t),
      orderByList: orderByList?.call(A2aTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [A2aTask]s in the list and returns the deleted rows.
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
  Future<List<A2aTask>> delete(
    _is.DatabaseSession session,
    List<A2aTask> rows, {
    _is.OrderByBuilder<A2aTaskTable>? orderBy,
    _is.OrderByListBuilder<A2aTaskTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<A2aTask>(
      rows,
      orderBy: orderBy?.call(A2aTask.t),
      orderByList: orderByList?.call(A2aTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [A2aTask].
  Future<A2aTask> deleteRow(
    _is.DatabaseSession session,
    A2aTask row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<A2aTask>(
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
  Future<List<A2aTask>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<A2aTaskTable> where,
    _is.OrderByBuilder<A2aTaskTable>? orderBy,
    _is.OrderByListBuilder<A2aTaskTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<A2aTask>(
      where: where(A2aTask.t),
      orderBy: orderBy?.call(A2aTask.t),
      orderByList: orderByList?.call(A2aTask.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<A2aTaskTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<A2aTask>(
      where: where?.call(A2aTask.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [A2aTask] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<A2aTaskTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<A2aTask>(
      where: where(A2aTask.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
