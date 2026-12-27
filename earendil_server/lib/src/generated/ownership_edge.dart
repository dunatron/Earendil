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
import 'assertion_state.dart' as _ie92j4gl;
import 'relationship_type.dart' as _iawv9y9m;

abstract class OwnershipEdge
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  OwnershipEdge._({
    this.id,
    required this.sourceEntityId,
    required this.targetEntityId,
    required this.relationshipType,
    this.sharePctMin,
    this.sharePctMax,
    this.votingPctMin,
    this.votingPctMax,
    this.controlBasis,
    required this.assertionState,
    this.validFrom,
    this.validTo,
    required this.sourceAssertionId,
  });

  factory OwnershipEdge({
    _is.UuidValue? id,
    required _is.UuidValue sourceEntityId,
    required _is.UuidValue targetEntityId,
    required _iawv9y9m.RelationshipType relationshipType,
    double? sharePctMin,
    double? sharePctMax,
    double? votingPctMin,
    double? votingPctMax,
    String? controlBasis,
    required _ie92j4gl.AssertionState assertionState,
    DateTime? validFrom,
    DateTime? validTo,
    required _is.UuidValue sourceAssertionId,
  }) = _OwnershipEdgeImpl;

  factory OwnershipEdge.fromJson(Map<String, dynamic> jsonSerialization) {
    return OwnershipEdge(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      sourceEntityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['sourceEntityId'],
      ),
      targetEntityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['targetEntityId'],
      ),
      relationshipType: _iawv9y9m.RelationshipType.fromJson(
        (jsonSerialization['relationshipType'] as String),
      ),
      sharePctMin: (jsonSerialization['sharePctMin'] as num?)?.toDouble(),
      sharePctMax: (jsonSerialization['sharePctMax'] as num?)?.toDouble(),
      votingPctMin: (jsonSerialization['votingPctMin'] as num?)?.toDouble(),
      votingPctMax: (jsonSerialization['votingPctMax'] as num?)?.toDouble(),
      controlBasis: jsonSerialization['controlBasis'] as String?,
      assertionState: _ie92j4gl.AssertionState.fromJson(
        (jsonSerialization['assertionState'] as String),
      ),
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

  static final t = OwnershipEdgeTable();

  static const db = OwnershipEdgeRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue sourceEntityId;

  _is.UuidValue targetEntityId;

  _iawv9y9m.RelationshipType relationshipType;

  double? sharePctMin;

  double? sharePctMax;

  double? votingPctMin;

  double? votingPctMax;

  String? controlBasis;

  _ie92j4gl.AssertionState assertionState;

  DateTime? validFrom;

  DateTime? validTo;

  _is.UuidValue sourceAssertionId;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [OwnershipEdge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  OwnershipEdge copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    _is.UuidValue? sourceEntityId,
    _is.UuidValue? targetEntityId,
    _iawv9y9m.RelationshipType? relationshipType,
    double? sharePctMin,
    double? sharePctMax,
    double? votingPctMin,
    double? votingPctMax,
    String? controlBasis,
    _ie92j4gl.AssertionState? assertionState,
    DateTime? validFrom = const _is.$UndefinedDateTime(),
    DateTime? validTo = const _is.$UndefinedDateTime(),
    _is.UuidValue? sourceAssertionId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OwnershipEdge',
      if (id != null) 'id': id?.toJson(),
      'sourceEntityId': sourceEntityId.toJson(),
      'targetEntityId': targetEntityId.toJson(),
      'relationshipType': relationshipType.toJson(),
      if (sharePctMin != null) 'sharePctMin': sharePctMin,
      if (sharePctMax != null) 'sharePctMax': sharePctMax,
      if (votingPctMin != null) 'votingPctMin': votingPctMin,
      if (votingPctMax != null) 'votingPctMax': votingPctMax,
      if (controlBasis != null) 'controlBasis': controlBasis,
      'assertionState': assertionState.toJson(),
      if (validFrom != null) 'validFrom': validFrom?.toJson(),
      if (validTo != null) 'validTo': validTo?.toJson(),
      'sourceAssertionId': sourceAssertionId.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OwnershipEdge',
      if (id != null) 'id': id?.toJson(),
      'sourceEntityId': sourceEntityId.toJson(),
      'targetEntityId': targetEntityId.toJson(),
      'relationshipType': relationshipType.toJson(),
      if (sharePctMin != null) 'sharePctMin': sharePctMin,
      if (sharePctMax != null) 'sharePctMax': sharePctMax,
      if (votingPctMin != null) 'votingPctMin': votingPctMin,
      if (votingPctMax != null) 'votingPctMax': votingPctMax,
      if (controlBasis != null) 'controlBasis': controlBasis,
      'assertionState': assertionState.toJson(),
      if (validFrom != null) 'validFrom': validFrom?.toJson(),
      if (validTo != null) 'validTo': validTo?.toJson(),
      'sourceAssertionId': sourceAssertionId.toJson(),
    };
  }

  static OwnershipEdgeInclude include() {
    return OwnershipEdgeInclude._();
  }

  static OwnershipEdgeIncludeList includeList({
    _is.WhereExpressionBuilder<OwnershipEdgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OwnershipEdgeTable>? orderBy,
    _is.OrderByListBuilder<OwnershipEdgeTable>? orderByList,
    OwnershipEdgeInclude? include,
  }) {
    return OwnershipEdgeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OwnershipEdge.t),
      orderByList: orderByList?.call(OwnershipEdge.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OwnershipEdgeImpl extends OwnershipEdge {
  _OwnershipEdgeImpl({
    _is.UuidValue? id,
    required _is.UuidValue sourceEntityId,
    required _is.UuidValue targetEntityId,
    required _iawv9y9m.RelationshipType relationshipType,
    double? sharePctMin,
    double? sharePctMax,
    double? votingPctMin,
    double? votingPctMax,
    String? controlBasis,
    required _ie92j4gl.AssertionState assertionState,
    DateTime? validFrom,
    DateTime? validTo,
    required _is.UuidValue sourceAssertionId,
  }) : super._(
         id: id,
         sourceEntityId: sourceEntityId,
         targetEntityId: targetEntityId,
         relationshipType: relationshipType,
         sharePctMin: sharePctMin,
         sharePctMax: sharePctMax,
         votingPctMin: votingPctMin,
         votingPctMax: votingPctMax,
         controlBasis: controlBasis,
         assertionState: assertionState,
         validFrom: validFrom,
         validTo: validTo,
         sourceAssertionId: sourceAssertionId,
       );

  /// Returns a shallow copy of this [OwnershipEdge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  OwnershipEdge copyWith({
    _is.UuidValue? id = const _is.$UndefinedUuidValue(),
    _is.UuidValue? sourceEntityId,
    _is.UuidValue? targetEntityId,
    _iawv9y9m.RelationshipType? relationshipType,
    Object? sharePctMin = _Undefined,
    Object? sharePctMax = _Undefined,
    Object? votingPctMin = _Undefined,
    Object? votingPctMax = _Undefined,
    Object? controlBasis = _Undefined,
    _ie92j4gl.AssertionState? assertionState,
    DateTime? validFrom = const _is.$UndefinedDateTime(),
    DateTime? validTo = const _is.$UndefinedDateTime(),
    _is.UuidValue? sourceAssertionId,
  }) {
    return OwnershipEdge(
      id: id is _is.UndefinedSentinel ? this.id : id,
      sourceEntityId: sourceEntityId ?? this.sourceEntityId,
      targetEntityId: targetEntityId ?? this.targetEntityId,
      relationshipType: relationshipType ?? this.relationshipType,
      sharePctMin: sharePctMin is double? ? sharePctMin : this.sharePctMin,
      sharePctMax: sharePctMax is double? ? sharePctMax : this.sharePctMax,
      votingPctMin: votingPctMin is double? ? votingPctMin : this.votingPctMin,
      votingPctMax: votingPctMax is double? ? votingPctMax : this.votingPctMax,
      controlBasis: controlBasis is String? ? controlBasis : this.controlBasis,
      assertionState: assertionState ?? this.assertionState,
      validFrom: validFrom is _is.UndefinedSentinel
          ? this.validFrom
          : validFrom,
      validTo: validTo is _is.UndefinedSentinel ? this.validTo : validTo,
      sourceAssertionId: sourceAssertionId ?? this.sourceAssertionId,
    );
  }
}

class OwnershipEdgeUpdateTable extends _is.UpdateTable<OwnershipEdgeTable> {
  OwnershipEdgeUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> sourceEntityId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.sourceEntityId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> targetEntityId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.targetEntityId,
    value,
  );

  _is.ColumnValue<_iawv9y9m.RelationshipType, _iawv9y9m.RelationshipType>
  relationshipType(_iawv9y9m.RelationshipType value) => _is.ColumnValue(
    table.relationshipType,
    value,
  );

  _is.ColumnValue<double, double> sharePctMin(double? value) => _is.ColumnValue(
    table.sharePctMin,
    value,
  );

  _is.ColumnValue<double, double> sharePctMax(double? value) => _is.ColumnValue(
    table.sharePctMax,
    value,
  );

  _is.ColumnValue<double, double> votingPctMin(double? value) =>
      _is.ColumnValue(
        table.votingPctMin,
        value,
      );

  _is.ColumnValue<double, double> votingPctMax(double? value) =>
      _is.ColumnValue(
        table.votingPctMax,
        value,
      );

  _is.ColumnValue<String, String> controlBasis(String? value) =>
      _is.ColumnValue(
        table.controlBasis,
        value,
      );

  _is.ColumnValue<_ie92j4gl.AssertionState, _ie92j4gl.AssertionState>
  assertionState(_ie92j4gl.AssertionState value) => _is.ColumnValue(
    table.assertionState,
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

class OwnershipEdgeTable extends _is.Table<_is.UuidValue?> {
  OwnershipEdgeTable({super.tableRelation})
    : super(tableName: 'ownership_edge') {
    updateTable = OwnershipEdgeUpdateTable(this);
    sourceEntityId = _is.ColumnUuid(
      'sourceEntityId',
      this,
    );
    targetEntityId = _is.ColumnUuid(
      'targetEntityId',
      this,
    );
    relationshipType = _is.ColumnEnum(
      'relationshipType',
      this,
      _is.EnumSerialization.byName,
    );
    sharePctMin = _is.ColumnDouble(
      'sharePctMin',
      this,
    );
    sharePctMax = _is.ColumnDouble(
      'sharePctMax',
      this,
    );
    votingPctMin = _is.ColumnDouble(
      'votingPctMin',
      this,
    );
    votingPctMax = _is.ColumnDouble(
      'votingPctMax',
      this,
    );
    controlBasis = _is.ColumnString(
      'controlBasis',
      this,
    );
    assertionState = _is.ColumnEnum(
      'assertionState',
      this,
      _is.EnumSerialization.byName,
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

  late final OwnershipEdgeUpdateTable updateTable;

  late final _is.ColumnUuid sourceEntityId;

  late final _is.ColumnUuid targetEntityId;

  late final _is.ColumnEnum<_iawv9y9m.RelationshipType> relationshipType;

  late final _is.ColumnDouble sharePctMin;

  late final _is.ColumnDouble sharePctMax;

  late final _is.ColumnDouble votingPctMin;

  late final _is.ColumnDouble votingPctMax;

  late final _is.ColumnString controlBasis;

  late final _is.ColumnEnum<_ie92j4gl.AssertionState> assertionState;

  late final _is.ColumnDateTime validFrom;

  late final _is.ColumnDateTime validTo;

  late final _is.ColumnUuid sourceAssertionId;

  @override
  List<_is.Column> get columns => [
    id,
    sourceEntityId,
    targetEntityId,
    relationshipType,
    sharePctMin,
    sharePctMax,
    votingPctMin,
    votingPctMax,
    controlBasis,
    assertionState,
    validFrom,
    validTo,
    sourceAssertionId,
  ];
}

class OwnershipEdgeInclude extends _is.IncludeObject {
  OwnershipEdgeInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => OwnershipEdge.t;
}

class OwnershipEdgeIncludeList extends _is.IncludeList {
  OwnershipEdgeIncludeList._({
    _is.WhereExpressionBuilder<OwnershipEdgeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(OwnershipEdge.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => OwnershipEdge.t;
}

class OwnershipEdgeRepository {
  const OwnershipEdgeRepository._();

  /// Returns a list of [OwnershipEdge]s matching the given query parameters.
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
  Future<List<OwnershipEdge>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OwnershipEdgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OwnershipEdgeTable>? orderBy,
    _is.OrderByListBuilder<OwnershipEdgeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<OwnershipEdge>(
      where: where?.call(OwnershipEdge.t),
      orderBy: orderBy?.call(OwnershipEdge.t),
      orderByList: orderByList?.call(OwnershipEdge.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [OwnershipEdge]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `OwnershipEdge.t`.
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
  _ida.Stream<List<OwnershipEdge>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OwnershipEdgeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OwnershipEdgeTable>? orderBy,
    _is.OrderByListBuilder<OwnershipEdgeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<OwnershipEdge>(
      where: where?.call(OwnershipEdge.t),
      orderBy: orderBy?.call(OwnershipEdge.t),
      orderByList: orderByList?.call(OwnershipEdge.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [OwnershipEdge] matching the given query parameters.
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
  Future<OwnershipEdge?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OwnershipEdgeTable>? where,
    int? offset,
    _is.OrderByBuilder<OwnershipEdgeTable>? orderBy,
    _is.OrderByListBuilder<OwnershipEdgeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<OwnershipEdge>(
      where: where?.call(OwnershipEdge.t),
      orderBy: orderBy?.call(OwnershipEdge.t),
      orderByList: orderByList?.call(OwnershipEdge.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [OwnershipEdge] by its [id] or null if no such row exists.
  Future<OwnershipEdge?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<OwnershipEdge>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [OwnershipEdge]s in the list and returns the inserted rows.
  ///
  /// The returned [OwnershipEdge]s will have their `id` fields set.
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
  Future<List<OwnershipEdge>> insert(
    _is.DatabaseSession session,
    List<OwnershipEdge> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<OwnershipEdge>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [OwnershipEdge] and returns the inserted row.
  ///
  /// The returned [OwnershipEdge] will have its `id` field set.
  Future<OwnershipEdge> insertRow(
    _is.DatabaseSession session,
    OwnershipEdge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<OwnershipEdge>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [OwnershipEdge]s in the list and returns the resulting rows.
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
  /// The returned [OwnershipEdge]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OwnershipEdge>> upsert(
    _is.DatabaseSession session,
    List<OwnershipEdge> rows, {
    required _is.ColumnSelections<OwnershipEdgeTable> conflictColumns,
    _is.ColumnSelections<OwnershipEdgeTable>? updateColumns,
    _is.WhereExpressionBuilder<OwnershipEdgeTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<OwnershipEdge>(
      rows,
      conflictColumns: conflictColumns(OwnershipEdge.t),
      updateColumns: updateColumns?.call(OwnershipEdge.t),
      updateWhere: updateWhere?.call(OwnershipEdge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [OwnershipEdge] and returns the resulting row.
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
  /// The returned [OwnershipEdge] will have its `id` field set.
  Future<OwnershipEdge?> upsertRow(
    _is.DatabaseSession session,
    OwnershipEdge row, {
    required _is.ColumnSelections<OwnershipEdgeTable> conflictColumns,
    _is.ColumnSelections<OwnershipEdgeTable>? updateColumns,
    _is.WhereExpressionBuilder<OwnershipEdgeTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<OwnershipEdge>(
      row,
      conflictColumns: conflictColumns(OwnershipEdge.t),
      updateColumns: updateColumns?.call(OwnershipEdge.t),
      updateWhere: updateWhere?.call(OwnershipEdge.t),
      transaction: transaction,
    );
  }

  /// Updates all [OwnershipEdge]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OwnershipEdge>> update(
    _is.DatabaseSession session,
    List<OwnershipEdge> rows, {
    _is.ColumnSelections<OwnershipEdgeTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<OwnershipEdge>(
      rows,
      columns: columns?.call(OwnershipEdge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [OwnershipEdge]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<OwnershipEdge> updateRow(
    _is.DatabaseSession session,
    OwnershipEdge row, {
    _is.ColumnSelections<OwnershipEdgeTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<OwnershipEdge>(
      row,
      columns: columns?.call(OwnershipEdge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OwnershipEdge] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<OwnershipEdge?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<OwnershipEdgeUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<OwnershipEdge>(
      id,
      columnValues: columnValues(OwnershipEdge.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [OwnershipEdge]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OwnershipEdge>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<OwnershipEdgeUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<OwnershipEdgeTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OwnershipEdgeTable>? orderBy,
    _is.OrderByListBuilder<OwnershipEdgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<OwnershipEdge>(
      columnValues: columnValues(OwnershipEdge.t.updateTable),
      where: where(OwnershipEdge.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OwnershipEdge.t),
      orderByList: orderByList?.call(OwnershipEdge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [OwnershipEdge]s in the list and returns the deleted rows.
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
  Future<List<OwnershipEdge>> delete(
    _is.DatabaseSession session,
    List<OwnershipEdge> rows, {
    _is.OrderByBuilder<OwnershipEdgeTable>? orderBy,
    _is.OrderByListBuilder<OwnershipEdgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<OwnershipEdge>(
      rows,
      orderBy: orderBy?.call(OwnershipEdge.t),
      orderByList: orderByList?.call(OwnershipEdge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [OwnershipEdge].
  Future<OwnershipEdge> deleteRow(
    _is.DatabaseSession session,
    OwnershipEdge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<OwnershipEdge>(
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
  Future<List<OwnershipEdge>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OwnershipEdgeTable> where,
    _is.OrderByBuilder<OwnershipEdgeTable>? orderBy,
    _is.OrderByListBuilder<OwnershipEdgeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<OwnershipEdge>(
      where: where(OwnershipEdge.t),
      orderBy: orderBy?.call(OwnershipEdge.t),
      orderByList: orderByList?.call(OwnershipEdge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OwnershipEdgeTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<OwnershipEdge>(
      where: where?.call(OwnershipEdge.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [OwnershipEdge] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OwnershipEdgeTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<OwnershipEdge>(
      where: where(OwnershipEdge.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
