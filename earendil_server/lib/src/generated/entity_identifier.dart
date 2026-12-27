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
import 'identifier_scheme.dart' as _ij72z7n9;

abstract class EntityIdentifier
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  EntityIdentifier._({
    this.id,
    required this.entityId,
    required this.country,
    required this.scheme,
    required this.value,
    required this.status,
    bool? isPrimary,
    this.validFrom,
    this.validTo,
    required this.sourceAssertionId,
  }) : isPrimary = isPrimary ?? false;

  factory EntityIdentifier({
    _is.UuidValue? id,
    required _is.UuidValue entityId,
    required String country,
    required _ij72z7n9.IdentifierScheme scheme,
    required String value,
    required String status,
    bool? isPrimary,
    DateTime? validFrom,
    DateTime? validTo,
    required _is.UuidValue sourceAssertionId,
  }) = _EntityIdentifierImpl;

  factory EntityIdentifier.fromJson(Map<String, dynamic> jsonSerialization) {
    return EntityIdentifier(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      entityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['entityId'],
      ),
      country: jsonSerialization['country'] as String,
      scheme: _ij72z7n9.IdentifierScheme.fromJson(
        (jsonSerialization['scheme'] as String),
      ),
      value: jsonSerialization['value'] as String,
      status: jsonSerialization['status'] as String,
      isPrimary: jsonSerialization['isPrimary'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isPrimary']),
      validFrom: jsonSerialization['validFrom'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['validFrom']),
      validTo: jsonSerialization['validTo'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['validTo']),
      sourceAssertionId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['sourceAssertionId'],
      ),
    );
  }

  static final t = EntityIdentifierTable();

  static const db = EntityIdentifierRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue entityId;

  String country;

  _ij72z7n9.IdentifierScheme scheme;

  String value;

  String status;

  bool isPrimary;

  DateTime? validFrom;

  DateTime? validTo;

  _is.UuidValue sourceAssertionId;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [EntityIdentifier]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  EntityIdentifier copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    _is.UuidValue? entityId,
    String? country,
    _ij72z7n9.IdentifierScheme? scheme,
    String? value,
    String? status,
    bool? isPrimary,
    DateTime? validFrom = const _is.$UndefinedDateTime(),
    DateTime? validTo = const _is.$UndefinedDateTime(),
    _is.UuidValue? sourceAssertionId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EntityIdentifier',
      if (id != null) 'id': id?.toJson(),
      'entityId': entityId.toJson(),
      'country': country,
      'scheme': scheme.toJson(),
      'value': value,
      'status': status,
      'isPrimary': isPrimary,
      if (validFrom != null) 'validFrom': validFrom?.toJson(),
      if (validTo != null) 'validTo': validTo?.toJson(),
      'sourceAssertionId': sourceAssertionId.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EntityIdentifier',
      if (id != null) 'id': id?.toJson(),
      'entityId': entityId.toJson(),
      'country': country,
      'scheme': scheme.toJson(),
      'value': value,
      'status': status,
      'isPrimary': isPrimary,
      if (validFrom != null) 'validFrom': validFrom?.toJson(),
      if (validTo != null) 'validTo': validTo?.toJson(),
      'sourceAssertionId': sourceAssertionId.toJson(),
    };
  }

  static EntityIdentifierInclude include() {
    return EntityIdentifierInclude._();
  }

  static EntityIdentifierIncludeList includeList({
    _is.WhereExpressionBuilder<EntityIdentifierTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EntityIdentifierTable>? orderBy,
    _is.OrderByListBuilder<EntityIdentifierTable>? orderByList,
    EntityIdentifierInclude? include,
  }) {
    return EntityIdentifierIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EntityIdentifier.t),
      orderByList: orderByList?.call(EntityIdentifier.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _EntityIdentifierImpl extends EntityIdentifier {
  _EntityIdentifierImpl({
    _is.UuidValue? id,
    required _is.UuidValue entityId,
    required String country,
    required _ij72z7n9.IdentifierScheme scheme,
    required String value,
    required String status,
    bool? isPrimary,
    DateTime? validFrom,
    DateTime? validTo,
    required _is.UuidValue sourceAssertionId,
  }) : super._(
         id: id,
         entityId: entityId,
         country: country,
         scheme: scheme,
         value: value,
         status: status,
         isPrimary: isPrimary,
         validFrom: validFrom,
         validTo: validTo,
         sourceAssertionId: sourceAssertionId,
       );

  /// Returns a shallow copy of this [EntityIdentifier]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  EntityIdentifier copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    _is.UuidValue? entityId,
    String? country,
    _ij72z7n9.IdentifierScheme? scheme,
    String? value,
    String? status,
    bool? isPrimary,
    DateTime? validFrom = const _is.$UndefinedDateTime(),
    DateTime? validTo = const _is.$UndefinedDateTime(),
    _is.UuidValue? sourceAssertionId,
  }) {
    return EntityIdentifier(
      id: id is _is.UndefinedSentinel ? this.id : id,
      entityId: entityId ?? this.entityId,
      country: country ?? this.country,
      scheme: scheme ?? this.scheme,
      value: value ?? this.value,
      status: status ?? this.status,
      isPrimary: isPrimary ?? this.isPrimary,
      validFrom: validFrom is _is.UndefinedSentinel
          ? this.validFrom
          : validFrom,
      validTo: validTo is _is.UndefinedSentinel ? this.validTo : validTo,
      sourceAssertionId: sourceAssertionId ?? this.sourceAssertionId,
    );
  }
}

class EntityIdentifierUpdateTable
    extends _is.UpdateTable<EntityIdentifierTable> {
  EntityIdentifierUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> entityId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.entityId,
        value,
      );

  _is.ColumnValue<String, String> country(String value) => _is.ColumnValue(
    table.country,
    value,
  );

  _is.ColumnValue<_ij72z7n9.IdentifierScheme, _ij72z7n9.IdentifierScheme>
  scheme(_ij72z7n9.IdentifierScheme value) => _is.ColumnValue(
    table.scheme,
    value,
  );

  _is.ColumnValue<String, String> value(String value) => _is.ColumnValue(
    table.value,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<bool, bool> isPrimary(bool value) => _is.ColumnValue(
    table.isPrimary,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> validFrom(DateTime? value) =>
      _is.ColumnValue(
        table.validFrom,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> validTo(DateTime? value) =>
      _is.ColumnValue(
        table.validTo,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> sourceAssertionId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.sourceAssertionId,
    value,
  );
}

class EntityIdentifierTable extends _is.Table<_is.UuidValue?> {
  EntityIdentifierTable({super.tableRelation})
    : super(tableName: 'entity_identifier') {
    updateTable = EntityIdentifierUpdateTable(this);
    entityId = _is.ColumnUuid(
      'entityId',
      this,
    );
    country = _is.ColumnString(
      'country',
      this,
    );
    scheme = _is.ColumnEnum(
      'scheme',
      this,
      _is.EnumSerialization.byName,
    );
    value = _is.ColumnString(
      'value',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    isPrimary = _is.ColumnBool(
      'isPrimary',
      this,
      hasDefault: true,
    );
    validFrom = _is.ColumnDateTime(
      'validFrom',
      this,
    );
    validTo = _is.ColumnDateTime(
      'validTo',
      this,
    );
    sourceAssertionId = _is.ColumnUuid(
      'sourceAssertionId',
      this,
    );
  }

  late final EntityIdentifierUpdateTable updateTable;

  late final _is.ColumnUuid entityId;

  late final _is.ColumnString country;

  late final _is.ColumnEnum<_ij72z7n9.IdentifierScheme> scheme;

  late final _is.ColumnString value;

  late final _is.ColumnString status;

  late final _is.ColumnBool isPrimary;

  late final _is.ColumnDateTime validFrom;

  late final _is.ColumnDateTime validTo;

  late final _is.ColumnUuid sourceAssertionId;

  @override
  List<_is.Column> get columns => [
    id,
    entityId,
    country,
    scheme,
    value,
    status,
    isPrimary,
    validFrom,
    validTo,
    sourceAssertionId,
  ];
}

class EntityIdentifierInclude extends _is.IncludeObject {
  EntityIdentifierInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => EntityIdentifier.t;
}

class EntityIdentifierIncludeList extends _is.IncludeList {
  EntityIdentifierIncludeList._({
    _is.WhereExpressionBuilder<EntityIdentifierTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(EntityIdentifier.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => EntityIdentifier.t;
}

class EntityIdentifierRepository {
  const EntityIdentifierRepository._();

  /// Returns a list of [EntityIdentifier]s matching the given query parameters.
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
  Future<List<EntityIdentifier>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EntityIdentifierTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EntityIdentifierTable>? orderBy,
    _is.OrderByListBuilder<EntityIdentifierTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<EntityIdentifier>(
      where: where?.call(EntityIdentifier.t),
      orderBy: orderBy?.call(EntityIdentifier.t),
      orderByList: orderByList?.call(EntityIdentifier.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [EntityIdentifier]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `EntityIdentifier.t`.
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
  _ida.Stream<List<EntityIdentifier>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EntityIdentifierTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EntityIdentifierTable>? orderBy,
    _is.OrderByListBuilder<EntityIdentifierTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<EntityIdentifier>(
      where: where?.call(EntityIdentifier.t),
      orderBy: orderBy?.call(EntityIdentifier.t),
      orderByList: orderByList?.call(EntityIdentifier.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [EntityIdentifier] matching the given query parameters.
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
  Future<EntityIdentifier?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EntityIdentifierTable>? where,
    int? offset,
    _is.OrderByBuilder<EntityIdentifierTable>? orderBy,
    _is.OrderByListBuilder<EntityIdentifierTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<EntityIdentifier>(
      where: where?.call(EntityIdentifier.t),
      orderBy: orderBy?.call(EntityIdentifier.t),
      orderByList: orderByList?.call(EntityIdentifier.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [EntityIdentifier] by its [id] or null if no such row exists.
  Future<EntityIdentifier?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<EntityIdentifier>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [EntityIdentifier]s in the list and returns the inserted rows.
  ///
  /// The returned [EntityIdentifier]s will have their `id` fields set.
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
  Future<List<EntityIdentifier>> insert(
    _is.DatabaseSession session,
    List<EntityIdentifier> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<EntityIdentifier>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [EntityIdentifier] and returns the inserted row.
  ///
  /// The returned [EntityIdentifier] will have its `id` field set.
  Future<EntityIdentifier> insertRow(
    _is.DatabaseSession session,
    EntityIdentifier row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<EntityIdentifier>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [EntityIdentifier]s in the list and returns the resulting rows.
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
  /// The returned [EntityIdentifier]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EntityIdentifier>> upsert(
    _is.DatabaseSession session,
    List<EntityIdentifier> rows, {
    required _is.ColumnSelections<EntityIdentifierTable> conflictColumns,
    _is.ColumnSelections<EntityIdentifierTable>? updateColumns,
    _is.WhereExpressionBuilder<EntityIdentifierTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<EntityIdentifier>(
      rows,
      conflictColumns: conflictColumns(EntityIdentifier.t),
      updateColumns: updateColumns?.call(EntityIdentifier.t),
      updateWhere: updateWhere?.call(EntityIdentifier.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [EntityIdentifier] and returns the resulting row.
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
  /// The returned [EntityIdentifier] will have its `id` field set.
  Future<EntityIdentifier?> upsertRow(
    _is.DatabaseSession session,
    EntityIdentifier row, {
    required _is.ColumnSelections<EntityIdentifierTable> conflictColumns,
    _is.ColumnSelections<EntityIdentifierTable>? updateColumns,
    _is.WhereExpressionBuilder<EntityIdentifierTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<EntityIdentifier>(
      row,
      conflictColumns: conflictColumns(EntityIdentifier.t),
      updateColumns: updateColumns?.call(EntityIdentifier.t),
      updateWhere: updateWhere?.call(EntityIdentifier.t),
      transaction: transaction,
    );
  }

  /// Updates all [EntityIdentifier]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EntityIdentifier>> update(
    _is.DatabaseSession session,
    List<EntityIdentifier> rows, {
    _is.ColumnSelections<EntityIdentifierTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<EntityIdentifier>(
      rows,
      columns: columns?.call(EntityIdentifier.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [EntityIdentifier]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<EntityIdentifier> updateRow(
    _is.DatabaseSession session,
    EntityIdentifier row, {
    _is.ColumnSelections<EntityIdentifierTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<EntityIdentifier>(
      row,
      columns: columns?.call(EntityIdentifier.t),
      transaction: transaction,
    );
  }

  /// Updates a single [EntityIdentifier] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<EntityIdentifier?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<EntityIdentifierUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<EntityIdentifier>(
      id,
      columnValues: columnValues(EntityIdentifier.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [EntityIdentifier]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EntityIdentifier>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<EntityIdentifierUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<EntityIdentifierTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EntityIdentifierTable>? orderBy,
    _is.OrderByListBuilder<EntityIdentifierTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<EntityIdentifier>(
      columnValues: columnValues(EntityIdentifier.t.updateTable),
      where: where(EntityIdentifier.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EntityIdentifier.t),
      orderByList: orderByList?.call(EntityIdentifier.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [EntityIdentifier]s in the list and returns the deleted rows.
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
  Future<List<EntityIdentifier>> delete(
    _is.DatabaseSession session,
    List<EntityIdentifier> rows, {
    _is.OrderByBuilder<EntityIdentifierTable>? orderBy,
    _is.OrderByListBuilder<EntityIdentifierTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<EntityIdentifier>(
      rows,
      orderBy: orderBy?.call(EntityIdentifier.t),
      orderByList: orderByList?.call(EntityIdentifier.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [EntityIdentifier].
  Future<EntityIdentifier> deleteRow(
    _is.DatabaseSession session,
    EntityIdentifier row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<EntityIdentifier>(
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
  Future<List<EntityIdentifier>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<EntityIdentifierTable> where,
    _is.OrderByBuilder<EntityIdentifierTable>? orderBy,
    _is.OrderByListBuilder<EntityIdentifierTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<EntityIdentifier>(
      where: where(EntityIdentifier.t),
      orderBy: orderBy?.call(EntityIdentifier.t),
      orderByList: orderByList?.call(EntityIdentifier.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EntityIdentifierTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<EntityIdentifier>(
      where: where?.call(EntityIdentifier.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [EntityIdentifier] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<EntityIdentifierTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<EntityIdentifier>(
      where: where(EntityIdentifier.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
