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

abstract class WatchlistEntry
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  WatchlistEntry._({
    this.id,
    required this.entityId,
    this.note,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  }) : lastObservedAssertionCount = lastObservedAssertionCount ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory WatchlistEntry({
    _is.UuidValue? id,
    required _is.UuidValue entityId,
    String? note,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  }) = _WatchlistEntryImpl;

  factory WatchlistEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return WatchlistEntry(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      entityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['entityId'],
      ),
      note: jsonSerialization['note'] as String?,
      lastObservedAssertionCount:
          jsonSerialization['lastObservedAssertionCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = WatchlistEntryTable();

  static const db = WatchlistEntryRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue entityId;

  String? note;

  int lastObservedAssertionCount;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [WatchlistEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  WatchlistEntry copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    _is.UuidValue? entityId,
    String? note,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WatchlistEntry',
      if (id != null) 'id': id?.toJson(),
      'entityId': entityId.toJson(),
      if (note != null) 'note': note,
      'lastObservedAssertionCount': lastObservedAssertionCount,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WatchlistEntry',
      if (id != null) 'id': id?.toJson(),
      'entityId': entityId.toJson(),
      if (note != null) 'note': note,
      'lastObservedAssertionCount': lastObservedAssertionCount,
      'createdAt': createdAt.toJson(),
    };
  }

  static WatchlistEntryInclude include() {
    return WatchlistEntryInclude._();
  }

  static WatchlistEntryIncludeList includeList({
    _is.WhereExpressionBuilder<WatchlistEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WatchlistEntryTable>? orderBy,
    _is.OrderByListBuilder<WatchlistEntryTable>? orderByList,
    WatchlistEntryInclude? include,
  }) {
    return WatchlistEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(WatchlistEntry.t),
      orderByList: orderByList?.call(WatchlistEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WatchlistEntryImpl extends WatchlistEntry {
  _WatchlistEntryImpl({
    _is.UuidValue? id,
    required _is.UuidValue entityId,
    String? note,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  }) : super._(
         id: id,
         entityId: entityId,
         note: note,
         lastObservedAssertionCount: lastObservedAssertionCount,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [WatchlistEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  WatchlistEntry copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    _is.UuidValue? entityId,
    Object? note = _Undefined,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  }) {
    return WatchlistEntry(
      id: id is _is.UndefinedSentinel ? this.id : id,
      entityId: entityId ?? this.entityId,
      note: note is String? ? note : this.note,
      lastObservedAssertionCount:
          lastObservedAssertionCount ?? this.lastObservedAssertionCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class WatchlistEntryUpdateTable extends _is.UpdateTable<WatchlistEntryTable> {
  WatchlistEntryUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> entityId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.entityId,
        value,
      );

  _is.ColumnValue<String, String> note(String? value) => _is.ColumnValue(
    table.note,
    value,
  );

  _is.ColumnValue<int, int> lastObservedAssertionCount(int value) =>
      _is.ColumnValue(
        table.lastObservedAssertionCount,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class WatchlistEntryTable extends _is.Table<_is.UuidValue?> {
  WatchlistEntryTable({super.tableRelation})
    : super(tableName: 'watchlist_entry') {
    updateTable = WatchlistEntryUpdateTable(this);
    entityId = _is.ColumnUuid(
      'entityId',
      this,
    );
    note = _is.ColumnString(
      'note',
      this,
    );
    lastObservedAssertionCount = _is.ColumnInt(
      'lastObservedAssertionCount',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final WatchlistEntryUpdateTable updateTable;

  late final _is.ColumnUuid entityId;

  late final _is.ColumnString note;

  late final _is.ColumnInt lastObservedAssertionCount;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    entityId,
    note,
    lastObservedAssertionCount,
    createdAt,
  ];
}

class WatchlistEntryInclude extends _is.IncludeObject {
  WatchlistEntryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => WatchlistEntry.t;
}

class WatchlistEntryIncludeList extends _is.IncludeList {
  WatchlistEntryIncludeList._({
    _is.WhereExpressionBuilder<WatchlistEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(WatchlistEntry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => WatchlistEntry.t;
}

class WatchlistEntryRepository {
  const WatchlistEntryRepository._();

  /// Returns a list of [WatchlistEntry]s matching the given query parameters.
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
  Future<List<WatchlistEntry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WatchlistEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WatchlistEntryTable>? orderBy,
    _is.OrderByListBuilder<WatchlistEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<WatchlistEntry>(
      where: where?.call(WatchlistEntry.t),
      orderBy: orderBy?.call(WatchlistEntry.t),
      orderByList: orderByList?.call(WatchlistEntry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [WatchlistEntry]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `WatchlistEntry.t`.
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
  _ida.Stream<List<WatchlistEntry>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WatchlistEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WatchlistEntryTable>? orderBy,
    _is.OrderByListBuilder<WatchlistEntryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<WatchlistEntry>(
      where: where?.call(WatchlistEntry.t),
      orderBy: orderBy?.call(WatchlistEntry.t),
      orderByList: orderByList?.call(WatchlistEntry.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [WatchlistEntry] matching the given query parameters.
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
  Future<WatchlistEntry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WatchlistEntryTable>? where,
    int? offset,
    _is.OrderByBuilder<WatchlistEntryTable>? orderBy,
    _is.OrderByListBuilder<WatchlistEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<WatchlistEntry>(
      where: where?.call(WatchlistEntry.t),
      orderBy: orderBy?.call(WatchlistEntry.t),
      orderByList: orderByList?.call(WatchlistEntry.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [WatchlistEntry] by its [id] or null if no such row exists.
  Future<WatchlistEntry?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<WatchlistEntry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [WatchlistEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [WatchlistEntry]s will have their `id` fields set.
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
  Future<List<WatchlistEntry>> insert(
    _is.DatabaseSession session,
    List<WatchlistEntry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<WatchlistEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [WatchlistEntry] and returns the inserted row.
  ///
  /// The returned [WatchlistEntry] will have its `id` field set.
  Future<WatchlistEntry> insertRow(
    _is.DatabaseSession session,
    WatchlistEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<WatchlistEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [WatchlistEntry]s in the list and returns the resulting rows.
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
  /// The returned [WatchlistEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WatchlistEntry>> upsert(
    _is.DatabaseSession session,
    List<WatchlistEntry> rows, {
    required _is.ColumnSelections<WatchlistEntryTable> conflictColumns,
    _is.ColumnSelections<WatchlistEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<WatchlistEntryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<WatchlistEntry>(
      rows,
      conflictColumns: conflictColumns(WatchlistEntry.t),
      updateColumns: updateColumns?.call(WatchlistEntry.t),
      updateWhere: updateWhere?.call(WatchlistEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [WatchlistEntry] and returns the resulting row.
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
  /// The returned [WatchlistEntry] will have its `id` field set.
  Future<WatchlistEntry?> upsertRow(
    _is.DatabaseSession session,
    WatchlistEntry row, {
    required _is.ColumnSelections<WatchlistEntryTable> conflictColumns,
    _is.ColumnSelections<WatchlistEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<WatchlistEntryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<WatchlistEntry>(
      row,
      conflictColumns: conflictColumns(WatchlistEntry.t),
      updateColumns: updateColumns?.call(WatchlistEntry.t),
      updateWhere: updateWhere?.call(WatchlistEntry.t),
      transaction: transaction,
    );
  }

  /// Updates all [WatchlistEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WatchlistEntry>> update(
    _is.DatabaseSession session,
    List<WatchlistEntry> rows, {
    _is.ColumnSelections<WatchlistEntryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<WatchlistEntry>(
      rows,
      columns: columns?.call(WatchlistEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [WatchlistEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<WatchlistEntry> updateRow(
    _is.DatabaseSession session,
    WatchlistEntry row, {
    _is.ColumnSelections<WatchlistEntryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<WatchlistEntry>(
      row,
      columns: columns?.call(WatchlistEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [WatchlistEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<WatchlistEntry?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<WatchlistEntryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<WatchlistEntry>(
      id,
      columnValues: columnValues(WatchlistEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [WatchlistEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WatchlistEntry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<WatchlistEntryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<WatchlistEntryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WatchlistEntryTable>? orderBy,
    _is.OrderByListBuilder<WatchlistEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<WatchlistEntry>(
      columnValues: columnValues(WatchlistEntry.t.updateTable),
      where: where(WatchlistEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(WatchlistEntry.t),
      orderByList: orderByList?.call(WatchlistEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [WatchlistEntry]s in the list and returns the deleted rows.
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
  Future<List<WatchlistEntry>> delete(
    _is.DatabaseSession session,
    List<WatchlistEntry> rows, {
    _is.OrderByBuilder<WatchlistEntryTable>? orderBy,
    _is.OrderByListBuilder<WatchlistEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<WatchlistEntry>(
      rows,
      orderBy: orderBy?.call(WatchlistEntry.t),
      orderByList: orderByList?.call(WatchlistEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [WatchlistEntry].
  Future<WatchlistEntry> deleteRow(
    _is.DatabaseSession session,
    WatchlistEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<WatchlistEntry>(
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
  Future<List<WatchlistEntry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<WatchlistEntryTable> where,
    _is.OrderByBuilder<WatchlistEntryTable>? orderBy,
    _is.OrderByListBuilder<WatchlistEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<WatchlistEntry>(
      where: where(WatchlistEntry.t),
      orderBy: orderBy?.call(WatchlistEntry.t),
      orderByList: orderByList?.call(WatchlistEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WatchlistEntryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<WatchlistEntry>(
      where: where?.call(WatchlistEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [WatchlistEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<WatchlistEntryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<WatchlistEntry>(
      where: where(WatchlistEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
