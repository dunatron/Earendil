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

abstract class AccessAuditLog
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  AccessAuditLog._({
    this.id,
    required this.actorRef,
    required this.action,
    this.targetEntityId,
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  }) : containsNaturalPersonPii = containsNaturalPersonPii ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory AccessAuditLog({
    _is.UuidValue? id,
    required String actorRef,
    required String action,
    _is.UuidValue? targetEntityId,
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  }) = _AccessAuditLogImpl;

  factory AccessAuditLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return AccessAuditLog(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      actorRef: jsonSerialization['actorRef'] as String,
      action: jsonSerialization['action'] as String,
      targetEntityId: jsonSerialization['targetEntityId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['targetEntityId'],
            ),
      containsNaturalPersonPii:
          jsonSerialization['containsNaturalPersonPii'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(
              jsonSerialization['containsNaturalPersonPii'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = AccessAuditLogTable();

  static const db = AccessAuditLogRepository._();

  @override
  _is.UuidValue? id;

  String actorRef;

  String action;

  _is.UuidValue? targetEntityId;

  bool containsNaturalPersonPii;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [AccessAuditLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AccessAuditLog copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? actorRef,
    String? action,
    _is.UuidValue? targetEntityId = const _is.$UndefinedUuidValue(),
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AccessAuditLog',
      if (id != null) 'id': id?.toJson(),
      'actorRef': actorRef,
      'action': action,
      if (targetEntityId != null) 'targetEntityId': targetEntityId?.toJson(),
      'containsNaturalPersonPii': containsNaturalPersonPii,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AccessAuditLog',
      if (id != null) 'id': id?.toJson(),
      'actorRef': actorRef,
      'action': action,
      if (targetEntityId != null) 'targetEntityId': targetEntityId?.toJson(),
      'containsNaturalPersonPii': containsNaturalPersonPii,
      'createdAt': createdAt.toJson(),
    };
  }

  static AccessAuditLogInclude include() {
    return AccessAuditLogInclude._();
  }

  static AccessAuditLogIncludeList includeList({
    _is.WhereExpressionBuilder<AccessAuditLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AccessAuditLogTable>? orderBy,
    _is.OrderByListBuilder<AccessAuditLogTable>? orderByList,
    AccessAuditLogInclude? include,
  }) {
    return AccessAuditLogIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AccessAuditLog.t),
      orderByList: orderByList?.call(AccessAuditLog.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _AccessAuditLogImpl extends AccessAuditLog {
  _AccessAuditLogImpl({
    _is.UuidValue? id,
    required String actorRef,
    required String action,
    _is.UuidValue? targetEntityId,
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  }) : super._(
         id: id,
         actorRef: actorRef,
         action: action,
         targetEntityId: targetEntityId,
         containsNaturalPersonPii: containsNaturalPersonPii,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AccessAuditLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AccessAuditLog copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? actorRef,
    String? action,
    _is.UuidValue? targetEntityId = const _is.$UndefinedUuidValue(),
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  }) {
    return AccessAuditLog(
      id: id is _is.UndefinedSentinel ? this.id : id,
      actorRef: actorRef ?? this.actorRef,
      action: action ?? this.action,
      targetEntityId: targetEntityId is _is.UndefinedSentinel
          ? this.targetEntityId
          : targetEntityId,
      containsNaturalPersonPii:
          containsNaturalPersonPii ?? this.containsNaturalPersonPii,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AccessAuditLogUpdateTable extends _is.UpdateTable<AccessAuditLogTable> {
  AccessAuditLogUpdateTable(super.table);

  _is.ColumnValue<String, String> actorRef(String value) => _is.ColumnValue(
    table.actorRef,
    value,
  );

  _is.ColumnValue<String, String> action(String value) => _is.ColumnValue(
    table.action,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> targetEntityId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.targetEntityId,
    value,
  );

  _is.ColumnValue<bool, bool> containsNaturalPersonPii(bool value) =>
      _is.ColumnValue(
        table.containsNaturalPersonPii,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class AccessAuditLogTable extends _is.Table<_is.UuidValue?> {
  AccessAuditLogTable({super.tableRelation})
    : super(tableName: 'access_audit_log') {
    updateTable = AccessAuditLogUpdateTable(this);
    actorRef = _is.ColumnString(
      'actorRef',
      this,
    );
    action = _is.ColumnString(
      'action',
      this,
    );
    targetEntityId = _is.ColumnUuid(
      'targetEntityId',
      this,
    );
    containsNaturalPersonPii = _is.ColumnBool(
      'containsNaturalPersonPii',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final AccessAuditLogUpdateTable updateTable;

  late final _is.ColumnString actorRef;

  late final _is.ColumnString action;

  late final _is.ColumnUuid targetEntityId;

  late final _is.ColumnBool containsNaturalPersonPii;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    actorRef,
    action,
    targetEntityId,
    containsNaturalPersonPii,
    createdAt,
  ];
}

class AccessAuditLogInclude extends _is.IncludeObject {
  AccessAuditLogInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => AccessAuditLog.t;
}

class AccessAuditLogIncludeList extends _is.IncludeList {
  AccessAuditLogIncludeList._({
    _is.WhereExpressionBuilder<AccessAuditLogTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AccessAuditLog.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => AccessAuditLog.t;
}

class AccessAuditLogRepository {
  const AccessAuditLogRepository._();

  /// Returns a list of [AccessAuditLog]s matching the given query parameters.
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
  Future<List<AccessAuditLog>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AccessAuditLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AccessAuditLogTable>? orderBy,
    _is.OrderByListBuilder<AccessAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AccessAuditLog>(
      where: where?.call(AccessAuditLog.t),
      orderBy: orderBy?.call(AccessAuditLog.t),
      orderByList: orderByList?.call(AccessAuditLog.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AccessAuditLog]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `AccessAuditLog.t`.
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
  _ida.Stream<List<AccessAuditLog>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AccessAuditLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AccessAuditLogTable>? orderBy,
    _is.OrderByListBuilder<AccessAuditLogTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AccessAuditLog>(
      where: where?.call(AccessAuditLog.t),
      orderBy: orderBy?.call(AccessAuditLog.t),
      orderByList: orderByList?.call(AccessAuditLog.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AccessAuditLog] matching the given query parameters.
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
  Future<AccessAuditLog?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AccessAuditLogTable>? where,
    int? offset,
    _is.OrderByBuilder<AccessAuditLogTable>? orderBy,
    _is.OrderByListBuilder<AccessAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AccessAuditLog>(
      where: where?.call(AccessAuditLog.t),
      orderBy: orderBy?.call(AccessAuditLog.t),
      orderByList: orderByList?.call(AccessAuditLog.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AccessAuditLog] by its [id] or null if no such row exists.
  Future<AccessAuditLog?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AccessAuditLog>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AccessAuditLog]s in the list and returns the inserted rows.
  ///
  /// The returned [AccessAuditLog]s will have their `id` fields set.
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
  Future<List<AccessAuditLog>> insert(
    _is.DatabaseSession session,
    List<AccessAuditLog> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AccessAuditLog>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AccessAuditLog] and returns the inserted row.
  ///
  /// The returned [AccessAuditLog] will have its `id` field set.
  Future<AccessAuditLog> insertRow(
    _is.DatabaseSession session,
    AccessAuditLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AccessAuditLog>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AccessAuditLog]s in the list and returns the resulting rows.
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
  /// The returned [AccessAuditLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AccessAuditLog>> upsert(
    _is.DatabaseSession session,
    List<AccessAuditLog> rows, {
    required _is.ColumnSelections<AccessAuditLogTable> conflictColumns,
    _is.ColumnSelections<AccessAuditLogTable>? updateColumns,
    _is.WhereExpressionBuilder<AccessAuditLogTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AccessAuditLog>(
      rows,
      conflictColumns: conflictColumns(AccessAuditLog.t),
      updateColumns: updateColumns?.call(AccessAuditLog.t),
      updateWhere: updateWhere?.call(AccessAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AccessAuditLog] and returns the resulting row.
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
  /// The returned [AccessAuditLog] will have its `id` field set.
  Future<AccessAuditLog?> upsertRow(
    _is.DatabaseSession session,
    AccessAuditLog row, {
    required _is.ColumnSelections<AccessAuditLogTable> conflictColumns,
    _is.ColumnSelections<AccessAuditLogTable>? updateColumns,
    _is.WhereExpressionBuilder<AccessAuditLogTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AccessAuditLog>(
      row,
      conflictColumns: conflictColumns(AccessAuditLog.t),
      updateColumns: updateColumns?.call(AccessAuditLog.t),
      updateWhere: updateWhere?.call(AccessAuditLog.t),
      transaction: transaction,
    );
  }

  /// Updates all [AccessAuditLog]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AccessAuditLog>> update(
    _is.DatabaseSession session,
    List<AccessAuditLog> rows, {
    _is.ColumnSelections<AccessAuditLogTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AccessAuditLog>(
      rows,
      columns: columns?.call(AccessAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AccessAuditLog]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AccessAuditLog> updateRow(
    _is.DatabaseSession session,
    AccessAuditLog row, {
    _is.ColumnSelections<AccessAuditLogTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AccessAuditLog>(
      row,
      columns: columns?.call(AccessAuditLog.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AccessAuditLog] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AccessAuditLog?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<AccessAuditLogUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AccessAuditLog>(
      id,
      columnValues: columnValues(AccessAuditLog.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AccessAuditLog]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AccessAuditLog>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AccessAuditLogUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<AccessAuditLogTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AccessAuditLogTable>? orderBy,
    _is.OrderByListBuilder<AccessAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AccessAuditLog>(
      columnValues: columnValues(AccessAuditLog.t.updateTable),
      where: where(AccessAuditLog.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AccessAuditLog.t),
      orderByList: orderByList?.call(AccessAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AccessAuditLog]s in the list and returns the deleted rows.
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
  Future<List<AccessAuditLog>> delete(
    _is.DatabaseSession session,
    List<AccessAuditLog> rows, {
    _is.OrderByBuilder<AccessAuditLogTable>? orderBy,
    _is.OrderByListBuilder<AccessAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AccessAuditLog>(
      rows,
      orderBy: orderBy?.call(AccessAuditLog.t),
      orderByList: orderByList?.call(AccessAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AccessAuditLog].
  Future<AccessAuditLog> deleteRow(
    _is.DatabaseSession session,
    AccessAuditLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AccessAuditLog>(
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
  Future<List<AccessAuditLog>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AccessAuditLogTable> where,
    _is.OrderByBuilder<AccessAuditLogTable>? orderBy,
    _is.OrderByListBuilder<AccessAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AccessAuditLog>(
      where: where(AccessAuditLog.t),
      orderBy: orderBy?.call(AccessAuditLog.t),
      orderByList: orderByList?.call(AccessAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AccessAuditLogTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AccessAuditLog>(
      where: where?.call(AccessAuditLog.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AccessAuditLog] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AccessAuditLogTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AccessAuditLog>(
      where: where(AccessAuditLog.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
