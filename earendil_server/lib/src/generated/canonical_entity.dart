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
import 'entity_kind.dart' as _iuzzio6g;

abstract class CanonicalEntity
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  CanonicalEntity._({
    this.id,
    required this.canonicalName,
    this.legalForm,
    required this.primaryJurisdiction,
    required this.status,
    required this.entityKind,
    this.incorporatedAt,
    this.dissolvedAt,
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : privacySuppressed = privacySuppressed ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory CanonicalEntity({
    _is.UuidValue? id,
    required String canonicalName,
    String? legalForm,
    required String primaryJurisdiction,
    required String status,
    required _iuzzio6g.EntityKind entityKind,
    DateTime? incorporatedAt,
    DateTime? dissolvedAt,
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _CanonicalEntityImpl;

  factory CanonicalEntity.fromJson(Map<String, dynamic> jsonSerialization) {
    return CanonicalEntity(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      canonicalName: jsonSerialization['canonicalName'] as String,
      legalForm: jsonSerialization['legalForm'] as String?,
      primaryJurisdiction: jsonSerialization['primaryJurisdiction'] as String,
      status: jsonSerialization['status'] as String,
      entityKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['entityKind'] as String),
      ),
      incorporatedAt: jsonSerialization['incorporatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['incorporatedAt'],
            ),
      dissolvedAt: jsonSerialization['dissolvedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['dissolvedAt'],
            ),
      privacySuppressed: jsonSerialization['privacySuppressed'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(
              jsonSerialization['privacySuppressed'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = CanonicalEntityTable();

  static const db = CanonicalEntityRepository._();

  @override
  _is.UuidValue? id;

  String canonicalName;

  String? legalForm;

  String primaryJurisdiction;

  String status;

  _iuzzio6g.EntityKind entityKind;

  DateTime? incorporatedAt;

  DateTime? dissolvedAt;

  bool privacySuppressed;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [CanonicalEntity]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CanonicalEntity copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? canonicalName,
    String? legalForm,
    String? primaryJurisdiction,
    String? status,
    _iuzzio6g.EntityKind? entityKind,
    DateTime? incorporatedAt = const _is.$UndefinedDateTime(),
    DateTime? dissolvedAt = const _is.$UndefinedDateTime(),
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CanonicalEntity',
      if (id != null) 'id': id?.toJson(),
      'canonicalName': canonicalName,
      if (legalForm != null) 'legalForm': legalForm,
      'primaryJurisdiction': primaryJurisdiction,
      'status': status,
      'entityKind': entityKind.toJson(),
      if (incorporatedAt != null) 'incorporatedAt': incorporatedAt?.toJson(),
      if (dissolvedAt != null) 'dissolvedAt': dissolvedAt?.toJson(),
      'privacySuppressed': privacySuppressed,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CanonicalEntity',
      if (id != null) 'id': id?.toJson(),
      'canonicalName': canonicalName,
      if (legalForm != null) 'legalForm': legalForm,
      'primaryJurisdiction': primaryJurisdiction,
      'status': status,
      'entityKind': entityKind.toJson(),
      if (incorporatedAt != null) 'incorporatedAt': incorporatedAt?.toJson(),
      if (dissolvedAt != null) 'dissolvedAt': dissolvedAt?.toJson(),
      'privacySuppressed': privacySuppressed,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static CanonicalEntityInclude include() {
    return CanonicalEntityInclude._();
  }

  static CanonicalEntityIncludeList includeList({
    _is.WhereExpressionBuilder<CanonicalEntityTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CanonicalEntityTable>? orderBy,
    _is.OrderByListBuilder<CanonicalEntityTable>? orderByList,
    CanonicalEntityInclude? include,
  }) {
    return CanonicalEntityIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CanonicalEntity.t),
      orderByList: orderByList?.call(CanonicalEntity.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CanonicalEntityImpl extends CanonicalEntity {
  _CanonicalEntityImpl({
    _is.UuidValue? id,
    required String canonicalName,
    String? legalForm,
    required String primaryJurisdiction,
    required String status,
    required _iuzzio6g.EntityKind entityKind,
    DateTime? incorporatedAt,
    DateTime? dissolvedAt,
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         canonicalName: canonicalName,
         legalForm: legalForm,
         primaryJurisdiction: primaryJurisdiction,
         status: status,
         entityKind: entityKind,
         incorporatedAt: incorporatedAt,
         dissolvedAt: dissolvedAt,
         privacySuppressed: privacySuppressed,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CanonicalEntity]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CanonicalEntity copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    String? canonicalName,
    Object? legalForm = _Undefined,
    String? primaryJurisdiction,
    String? status,
    _iuzzio6g.EntityKind? entityKind,
    DateTime? incorporatedAt = const _is.$UndefinedDateTime(),
    DateTime? dissolvedAt = const _is.$UndefinedDateTime(),
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CanonicalEntity(
      id: id is _is.UndefinedSentinel ? this.id : id,
      canonicalName: canonicalName ?? this.canonicalName,
      legalForm: legalForm is String? ? legalForm : this.legalForm,
      primaryJurisdiction: primaryJurisdiction ?? this.primaryJurisdiction,
      status: status ?? this.status,
      entityKind: entityKind ?? this.entityKind,
      incorporatedAt: incorporatedAt is _is.UndefinedSentinel
          ? this.incorporatedAt
          : incorporatedAt,
      dissolvedAt: dissolvedAt is _is.UndefinedSentinel
          ? this.dissolvedAt
          : dissolvedAt,
      privacySuppressed: privacySuppressed ?? this.privacySuppressed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CanonicalEntityUpdateTable extends _is.UpdateTable<CanonicalEntityTable> {
  CanonicalEntityUpdateTable(super.table);

  _is.ColumnValue<String, String> canonicalName(String value) =>
      _is.ColumnValue(
        table.canonicalName,
        value,
      );

  _is.ColumnValue<String, String> legalForm(String? value) => _is.ColumnValue(
    table.legalForm,
    value,
  );

  _is.ColumnValue<String, String> primaryJurisdiction(String value) =>
      _is.ColumnValue(
        table.primaryJurisdiction,
        value,
      );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<_iuzzio6g.EntityKind, _iuzzio6g.EntityKind> entityKind(
    _iuzzio6g.EntityKind value,
  ) => _is.ColumnValue(
    table.entityKind,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> incorporatedAt(DateTime? value) =>
      _is.ColumnValue(
        table.incorporatedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> dissolvedAt(DateTime? value) =>
      _is.ColumnValue(
        table.dissolvedAt,
        value,
      );

  _is.ColumnValue<bool, bool> privacySuppressed(bool value) => _is.ColumnValue(
    table.privacySuppressed,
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

class CanonicalEntityTable extends _is.Table<_is.UuidValue?> {
  CanonicalEntityTable({super.tableRelation})
    : super(tableName: 'canonical_entity') {
    updateTable = CanonicalEntityUpdateTable(this);
    canonicalName = _is.ColumnString(
      'canonicalName',
      this,
    );
    legalForm = _is.ColumnString(
      'legalForm',
      this,
    );
    primaryJurisdiction = _is.ColumnString(
      'primaryJurisdiction',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    entityKind = _is.ColumnEnum(
      'entityKind',
      this,
      _is.EnumSerialization.byName,
    );
    incorporatedAt = _is.ColumnDateTime(
      'incorporatedAt',
      this,
    );
    dissolvedAt = _is.ColumnDateTime(
      'dissolvedAt',
      this,
    );
    privacySuppressed = _is.ColumnBool(
      'privacySuppressed',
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

  late final CanonicalEntityUpdateTable updateTable;

  late final _is.ColumnString canonicalName;

  late final _is.ColumnString legalForm;

  late final _is.ColumnString primaryJurisdiction;

  late final _is.ColumnString status;

  late final _is.ColumnEnum<_iuzzio6g.EntityKind> entityKind;

  late final _is.ColumnDateTime incorporatedAt;

  late final _is.ColumnDateTime dissolvedAt;

  late final _is.ColumnBool privacySuppressed;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    canonicalName,
    legalForm,
    primaryJurisdiction,
    status,
    entityKind,
    incorporatedAt,
    dissolvedAt,
    privacySuppressed,
    createdAt,
    updatedAt,
  ];
}

class CanonicalEntityInclude extends _is.IncludeObject {
  CanonicalEntityInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => CanonicalEntity.t;
}

class CanonicalEntityIncludeList extends _is.IncludeList {
  CanonicalEntityIncludeList._({
    _is.WhereExpressionBuilder<CanonicalEntityTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CanonicalEntity.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => CanonicalEntity.t;
}

class CanonicalEntityRepository {
  const CanonicalEntityRepository._();

  /// Returns a list of [CanonicalEntity]s matching the given query parameters.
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
  Future<List<CanonicalEntity>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CanonicalEntityTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CanonicalEntityTable>? orderBy,
    _is.OrderByListBuilder<CanonicalEntityTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CanonicalEntity>(
      where: where?.call(CanonicalEntity.t),
      orderBy: orderBy?.call(CanonicalEntity.t),
      orderByList: orderByList?.call(CanonicalEntity.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CanonicalEntity]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CanonicalEntity.t`.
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
  _ida.Stream<List<CanonicalEntity>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CanonicalEntityTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CanonicalEntityTable>? orderBy,
    _is.OrderByListBuilder<CanonicalEntityTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CanonicalEntity>(
      where: where?.call(CanonicalEntity.t),
      orderBy: orderBy?.call(CanonicalEntity.t),
      orderByList: orderByList?.call(CanonicalEntity.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CanonicalEntity] matching the given query parameters.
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
  Future<CanonicalEntity?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CanonicalEntityTable>? where,
    int? offset,
    _is.OrderByBuilder<CanonicalEntityTable>? orderBy,
    _is.OrderByListBuilder<CanonicalEntityTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CanonicalEntity>(
      where: where?.call(CanonicalEntity.t),
      orderBy: orderBy?.call(CanonicalEntity.t),
      orderByList: orderByList?.call(CanonicalEntity.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CanonicalEntity] by its [id] or null if no such row exists.
  Future<CanonicalEntity?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CanonicalEntity>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CanonicalEntity]s in the list and returns the inserted rows.
  ///
  /// The returned [CanonicalEntity]s will have their `id` fields set.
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
  Future<List<CanonicalEntity>> insert(
    _is.DatabaseSession session,
    List<CanonicalEntity> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CanonicalEntity>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CanonicalEntity] and returns the inserted row.
  ///
  /// The returned [CanonicalEntity] will have its `id` field set.
  Future<CanonicalEntity> insertRow(
    _is.DatabaseSession session,
    CanonicalEntity row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CanonicalEntity>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CanonicalEntity]s in the list and returns the resulting rows.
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
  /// The returned [CanonicalEntity]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CanonicalEntity>> upsert(
    _is.DatabaseSession session,
    List<CanonicalEntity> rows, {
    required _is.ColumnSelections<CanonicalEntityTable> conflictColumns,
    _is.ColumnSelections<CanonicalEntityTable>? updateColumns,
    _is.WhereExpressionBuilder<CanonicalEntityTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CanonicalEntity>(
      rows,
      conflictColumns: conflictColumns(CanonicalEntity.t),
      updateColumns: updateColumns?.call(CanonicalEntity.t),
      updateWhere: updateWhere?.call(CanonicalEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CanonicalEntity] and returns the resulting row.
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
  /// The returned [CanonicalEntity] will have its `id` field set.
  Future<CanonicalEntity?> upsertRow(
    _is.DatabaseSession session,
    CanonicalEntity row, {
    required _is.ColumnSelections<CanonicalEntityTable> conflictColumns,
    _is.ColumnSelections<CanonicalEntityTable>? updateColumns,
    _is.WhereExpressionBuilder<CanonicalEntityTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CanonicalEntity>(
      row,
      conflictColumns: conflictColumns(CanonicalEntity.t),
      updateColumns: updateColumns?.call(CanonicalEntity.t),
      updateWhere: updateWhere?.call(CanonicalEntity.t),
      transaction: transaction,
    );
  }

  /// Updates all [CanonicalEntity]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CanonicalEntity>> update(
    _is.DatabaseSession session,
    List<CanonicalEntity> rows, {
    _is.ColumnSelections<CanonicalEntityTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CanonicalEntity>(
      rows,
      columns: columns?.call(CanonicalEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CanonicalEntity]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CanonicalEntity> updateRow(
    _is.DatabaseSession session,
    CanonicalEntity row, {
    _is.ColumnSelections<CanonicalEntityTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CanonicalEntity>(
      row,
      columns: columns?.call(CanonicalEntity.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CanonicalEntity] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CanonicalEntity?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<CanonicalEntityUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CanonicalEntity>(
      id,
      columnValues: columnValues(CanonicalEntity.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CanonicalEntity]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CanonicalEntity>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CanonicalEntityUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<CanonicalEntityTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CanonicalEntityTable>? orderBy,
    _is.OrderByListBuilder<CanonicalEntityTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CanonicalEntity>(
      columnValues: columnValues(CanonicalEntity.t.updateTable),
      where: where(CanonicalEntity.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CanonicalEntity.t),
      orderByList: orderByList?.call(CanonicalEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CanonicalEntity]s in the list and returns the deleted rows.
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
  Future<List<CanonicalEntity>> delete(
    _is.DatabaseSession session,
    List<CanonicalEntity> rows, {
    _is.OrderByBuilder<CanonicalEntityTable>? orderBy,
    _is.OrderByListBuilder<CanonicalEntityTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CanonicalEntity>(
      rows,
      orderBy: orderBy?.call(CanonicalEntity.t),
      orderByList: orderByList?.call(CanonicalEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CanonicalEntity].
  Future<CanonicalEntity> deleteRow(
    _is.DatabaseSession session,
    CanonicalEntity row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CanonicalEntity>(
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
  Future<List<CanonicalEntity>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CanonicalEntityTable> where,
    _is.OrderByBuilder<CanonicalEntityTable>? orderBy,
    _is.OrderByListBuilder<CanonicalEntityTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CanonicalEntity>(
      where: where(CanonicalEntity.t),
      orderBy: orderBy?.call(CanonicalEntity.t),
      orderByList: orderByList?.call(CanonicalEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CanonicalEntityTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CanonicalEntity>(
      where: where?.call(CanonicalEntity.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CanonicalEntity] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CanonicalEntityTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CanonicalEntity>(
      where: where(CanonicalEntity.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
