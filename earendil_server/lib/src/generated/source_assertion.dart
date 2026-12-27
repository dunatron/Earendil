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

abstract class SourceAssertion
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  SourceAssertion._({
    this.id,
    required this.sourceRegistry,
    required this.sourceUrl,
    required this.payloadSha256,
    required this.rawPayloadJson,
    required this.licenseId,
    required this.observedAt,
    DateTime? ingestedAt,
  }) : ingestedAt = ingestedAt ?? DateTime.now();

  factory SourceAssertion({
    _is.UuidValue? id,
    required String sourceRegistry,
    required String sourceUrl,
    required String payloadSha256,
    required String rawPayloadJson,
    required String licenseId,
    required DateTime observedAt,
    DateTime? ingestedAt,
  }) = _SourceAssertionImpl;

  factory SourceAssertion.fromJson(Map<String, dynamic> jsonSerialization) {
    return SourceAssertion(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      sourceRegistry: jsonSerialization['sourceRegistry'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      payloadSha256: jsonSerialization['payloadSha256'] as String,
      rawPayloadJson: jsonSerialization['rawPayloadJson'] as String,
      licenseId: jsonSerialization['licenseId'] as String,
      observedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['observedAt'],
      ),
      ingestedAt: jsonSerialization['ingestedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['ingestedAt']),
    );
  }

  static final t = SourceAssertionTable();

  static const db = SourceAssertionRepository._();

  @override
  _is.UuidValue? id;

  String sourceRegistry;

  String sourceUrl;

  String payloadSha256;

  String rawPayloadJson;

  String licenseId;

  DateTime observedAt;

  DateTime ingestedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [SourceAssertion]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SourceAssertion copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? sourceRegistry,
    String? sourceUrl,
    String? payloadSha256,
    String? rawPayloadJson,
    String? licenseId,
    DateTime? observedAt,
    DateTime? ingestedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SourceAssertion',
      if (id != null) 'id': id?.toJson(),
      'sourceRegistry': sourceRegistry,
      'sourceUrl': sourceUrl,
      'payloadSha256': payloadSha256,
      'rawPayloadJson': rawPayloadJson,
      'licenseId': licenseId,
      'observedAt': observedAt.toJson(),
      'ingestedAt': ingestedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SourceAssertion',
      if (id != null) 'id': id?.toJson(),
      'sourceRegistry': sourceRegistry,
      'sourceUrl': sourceUrl,
      'payloadSha256': payloadSha256,
      'rawPayloadJson': rawPayloadJson,
      'licenseId': licenseId,
      'observedAt': observedAt.toJson(),
      'ingestedAt': ingestedAt.toJson(),
    };
  }

  static SourceAssertionInclude include() {
    return SourceAssertionInclude._();
  }

  static SourceAssertionIncludeList includeList({
    _is.WhereExpressionBuilder<SourceAssertionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SourceAssertionTable>? orderBy,
    _is.OrderByListBuilder<SourceAssertionTable>? orderByList,
    SourceAssertionInclude? include,
  }) {
    return SourceAssertionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SourceAssertion.t),
      orderByList: orderByList?.call(SourceAssertion.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _SourceAssertionImpl extends SourceAssertion {
  _SourceAssertionImpl({
    _is.UuidValue? id,
    required String sourceRegistry,
    required String sourceUrl,
    required String payloadSha256,
    required String rawPayloadJson,
    required String licenseId,
    required DateTime observedAt,
    DateTime? ingestedAt,
  }) : super._(
         id: id,
         sourceRegistry: sourceRegistry,
         sourceUrl: sourceUrl,
         payloadSha256: payloadSha256,
         rawPayloadJson: rawPayloadJson,
         licenseId: licenseId,
         observedAt: observedAt,
         ingestedAt: ingestedAt,
       );

  /// Returns a shallow copy of this [SourceAssertion]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SourceAssertion copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? sourceRegistry,
    String? sourceUrl,
    String? payloadSha256,
    String? rawPayloadJson,
    String? licenseId,
    DateTime? observedAt,
    DateTime? ingestedAt,
  }) {
    return SourceAssertion(
      id: id is _is.UndefinedSentinel ? this.id : id,
      sourceRegistry: sourceRegistry ?? this.sourceRegistry,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      rawPayloadJson: rawPayloadJson ?? this.rawPayloadJson,
      licenseId: licenseId ?? this.licenseId,
      observedAt: observedAt ?? this.observedAt,
      ingestedAt: ingestedAt ?? this.ingestedAt,
    );
  }
}

class SourceAssertionUpdateTable extends _is.UpdateTable<SourceAssertionTable> {
  SourceAssertionUpdateTable(super.table);

  _is.ColumnValue<String, String> sourceRegistry(String value) =>
      _is.ColumnValue(
        table.sourceRegistry,
        value,
      );

  _is.ColumnValue<String, String> sourceUrl(String value) => _is.ColumnValue(
    table.sourceUrl,
    value,
  );

  _is.ColumnValue<String, String> payloadSha256(String value) =>
      _is.ColumnValue(
        table.payloadSha256,
        value,
      );

  _is.ColumnValue<String, String> rawPayloadJson(String value) =>
      _is.ColumnValue(
        table.rawPayloadJson,
        value,
      );

  _is.ColumnValue<String, String> licenseId(String value) => _is.ColumnValue(
    table.licenseId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> observedAt(DateTime value) =>
      _is.ColumnValue(
        table.observedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> ingestedAt(DateTime value) =>
      _is.ColumnValue(
        table.ingestedAt,
        value,
      );
}

class SourceAssertionTable extends _is.Table<_is.UuidValue?> {
  SourceAssertionTable({super.tableRelation})
    : super(tableName: 'source_assertion') {
    updateTable = SourceAssertionUpdateTable(this);
    sourceRegistry = _is.ColumnString(
      'sourceRegistry',
      this,
    );
    sourceUrl = _is.ColumnString(
      'sourceUrl',
      this,
    );
    payloadSha256 = _is.ColumnString(
      'payloadSha256',
      this,
    );
    rawPayloadJson = _is.ColumnString(
      'rawPayloadJson',
      this,
    );
    licenseId = _is.ColumnString(
      'licenseId',
      this,
    );
    observedAt = _is.ColumnDateTime(
      'observedAt',
      this,
    );
    ingestedAt = _is.ColumnDateTime(
      'ingestedAt',
      this,
      hasDefault: true,
    );
  }

  late final SourceAssertionUpdateTable updateTable;

  late final _is.ColumnString sourceRegistry;

  late final _is.ColumnString sourceUrl;

  late final _is.ColumnString payloadSha256;

  late final _is.ColumnString rawPayloadJson;

  late final _is.ColumnString licenseId;

  late final _is.ColumnDateTime observedAt;

  late final _is.ColumnDateTime ingestedAt;

  @override
  List<_is.Column> get columns => [
    id,
    sourceRegistry,
    sourceUrl,
    payloadSha256,
    rawPayloadJson,
    licenseId,
    observedAt,
    ingestedAt,
  ];
}

class SourceAssertionInclude extends _is.IncludeObject {
  SourceAssertionInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => SourceAssertion.t;
}

class SourceAssertionIncludeList extends _is.IncludeList {
  SourceAssertionIncludeList._({
    _is.WhereExpressionBuilder<SourceAssertionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SourceAssertion.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => SourceAssertion.t;
}

class SourceAssertionRepository {
  const SourceAssertionRepository._();

  /// Returns a list of [SourceAssertion]s matching the given query parameters.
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
  Future<List<SourceAssertion>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SourceAssertionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SourceAssertionTable>? orderBy,
    _is.OrderByListBuilder<SourceAssertionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SourceAssertion>(
      where: where?.call(SourceAssertion.t),
      orderBy: orderBy?.call(SourceAssertion.t),
      orderByList: orderByList?.call(SourceAssertion.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SourceAssertion]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SourceAssertion.t`.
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
  _ida.Stream<List<SourceAssertion>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SourceAssertionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SourceAssertionTable>? orderBy,
    _is.OrderByListBuilder<SourceAssertionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SourceAssertion>(
      where: where?.call(SourceAssertion.t),
      orderBy: orderBy?.call(SourceAssertion.t),
      orderByList: orderByList?.call(SourceAssertion.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SourceAssertion] matching the given query parameters.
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
  Future<SourceAssertion?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SourceAssertionTable>? where,
    int? offset,
    _is.OrderByBuilder<SourceAssertionTable>? orderBy,
    _is.OrderByListBuilder<SourceAssertionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SourceAssertion>(
      where: where?.call(SourceAssertion.t),
      orderBy: orderBy?.call(SourceAssertion.t),
      orderByList: orderByList?.call(SourceAssertion.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SourceAssertion] by its [id] or null if no such row exists.
  Future<SourceAssertion?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SourceAssertion>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SourceAssertion]s in the list and returns the inserted rows.
  ///
  /// The returned [SourceAssertion]s will have their `id` fields set.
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
  Future<List<SourceAssertion>> insert(
    _is.DatabaseSession session,
    List<SourceAssertion> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SourceAssertion>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SourceAssertion] and returns the inserted row.
  ///
  /// The returned [SourceAssertion] will have its `id` field set.
  Future<SourceAssertion> insertRow(
    _is.DatabaseSession session,
    SourceAssertion row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SourceAssertion>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SourceAssertion]s in the list and returns the resulting rows.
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
  /// The returned [SourceAssertion]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SourceAssertion>> upsert(
    _is.DatabaseSession session,
    List<SourceAssertion> rows, {
    required _is.ColumnSelections<SourceAssertionTable> conflictColumns,
    _is.ColumnSelections<SourceAssertionTable>? updateColumns,
    _is.WhereExpressionBuilder<SourceAssertionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SourceAssertion>(
      rows,
      conflictColumns: conflictColumns(SourceAssertion.t),
      updateColumns: updateColumns?.call(SourceAssertion.t),
      updateWhere: updateWhere?.call(SourceAssertion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SourceAssertion] and returns the resulting row.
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
  /// The returned [SourceAssertion] will have its `id` field set.
  Future<SourceAssertion?> upsertRow(
    _is.DatabaseSession session,
    SourceAssertion row, {
    required _is.ColumnSelections<SourceAssertionTable> conflictColumns,
    _is.ColumnSelections<SourceAssertionTable>? updateColumns,
    _is.WhereExpressionBuilder<SourceAssertionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SourceAssertion>(
      row,
      conflictColumns: conflictColumns(SourceAssertion.t),
      updateColumns: updateColumns?.call(SourceAssertion.t),
      updateWhere: updateWhere?.call(SourceAssertion.t),
      transaction: transaction,
    );
  }

  /// Updates all [SourceAssertion]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SourceAssertion>> update(
    _is.DatabaseSession session,
    List<SourceAssertion> rows, {
    _is.ColumnSelections<SourceAssertionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SourceAssertion>(
      rows,
      columns: columns?.call(SourceAssertion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SourceAssertion]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SourceAssertion> updateRow(
    _is.DatabaseSession session,
    SourceAssertion row, {
    _is.ColumnSelections<SourceAssertionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SourceAssertion>(
      row,
      columns: columns?.call(SourceAssertion.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SourceAssertion] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SourceAssertion?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<SourceAssertionUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SourceAssertion>(
      id,
      columnValues: columnValues(SourceAssertion.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SourceAssertion]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SourceAssertion>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SourceAssertionUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<SourceAssertionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SourceAssertionTable>? orderBy,
    _is.OrderByListBuilder<SourceAssertionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SourceAssertion>(
      columnValues: columnValues(SourceAssertion.t.updateTable),
      where: where(SourceAssertion.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SourceAssertion.t),
      orderByList: orderByList?.call(SourceAssertion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SourceAssertion]s in the list and returns the deleted rows.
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
  Future<List<SourceAssertion>> delete(
    _is.DatabaseSession session,
    List<SourceAssertion> rows, {
    _is.OrderByBuilder<SourceAssertionTable>? orderBy,
    _is.OrderByListBuilder<SourceAssertionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SourceAssertion>(
      rows,
      orderBy: orderBy?.call(SourceAssertion.t),
      orderByList: orderByList?.call(SourceAssertion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SourceAssertion].
  Future<SourceAssertion> deleteRow(
    _is.DatabaseSession session,
    SourceAssertion row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SourceAssertion>(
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
  Future<List<SourceAssertion>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SourceAssertionTable> where,
    _is.OrderByBuilder<SourceAssertionTable>? orderBy,
    _is.OrderByListBuilder<SourceAssertionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SourceAssertion>(
      where: where(SourceAssertion.t),
      orderBy: orderBy?.call(SourceAssertion.t),
      orderByList: orderByList?.call(SourceAssertion.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SourceAssertionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SourceAssertion>(
      where: where?.call(SourceAssertion.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SourceAssertion] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SourceAssertionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SourceAssertion>(
      where: where(SourceAssertion.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
