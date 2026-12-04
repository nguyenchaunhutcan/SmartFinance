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
import 'package:serverpod/serverpod.dart' as _i1;

abstract class GamificationProfile
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  GamificationProfile._({
    this.id,
    required this.userId,
    required this.financialScore,
    required this.level,
    required this.currentStreak,
    required this.longestStreak,
    this.lastSyncDate,
  });

  factory GamificationProfile({
    int? id,
    required int userId,
    required int financialScore,
    required int level,
    required int currentStreak,
    required int longestStreak,
    DateTime? lastSyncDate,
  }) = _GamificationProfileImpl;

  factory GamificationProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return GamificationProfile(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as int,
      financialScore: jsonSerialization['financialScore'] as int,
      level: jsonSerialization['level'] as int,
      currentStreak: jsonSerialization['currentStreak'] as int,
      longestStreak: jsonSerialization['longestStreak'] as int,
      lastSyncDate: jsonSerialization['lastSyncDate'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastSyncDate'],
            ),
    );
  }

  static final t = GamificationProfileTable();

  static const db = GamificationProfileRepository._();

  @override
  int? id;

  int userId;

  int financialScore;

  int level;

  int currentStreak;

  int longestStreak;

  DateTime? lastSyncDate;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [GamificationProfile]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GamificationProfile copyWith({
    int? id,
    int? userId,
    int? financialScore,
    int? level,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastSyncDate,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GamificationProfile',
      if (id != null) 'id': id,
      'userId': userId,
      'financialScore': financialScore,
      'level': level,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastSyncDate != null) 'lastSyncDate': lastSyncDate?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GamificationProfile',
      if (id != null) 'id': id,
      'userId': userId,
      'financialScore': financialScore,
      'level': level,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastSyncDate != null) 'lastSyncDate': lastSyncDate?.toJson(),
    };
  }

  static GamificationProfileInclude include() {
    return GamificationProfileInclude._();
  }

  static GamificationProfileIncludeList includeList({
    _i1.WhereExpressionBuilder<GamificationProfileTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GamificationProfileTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GamificationProfileTable>? orderByList,
    GamificationProfileInclude? include,
  }) {
    return GamificationProfileIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GamificationProfile.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(GamificationProfile.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GamificationProfileImpl extends GamificationProfile {
  _GamificationProfileImpl({
    int? id,
    required int userId,
    required int financialScore,
    required int level,
    required int currentStreak,
    required int longestStreak,
    DateTime? lastSyncDate,
  }) : super._(
         id: id,
         userId: userId,
         financialScore: financialScore,
         level: level,
         currentStreak: currentStreak,
         longestStreak: longestStreak,
         lastSyncDate: lastSyncDate,
       );

  /// Returns a shallow copy of this [GamificationProfile]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GamificationProfile copyWith({
    Object? id = _Undefined,
    int? userId,
    int? financialScore,
    int? level,
    int? currentStreak,
    int? longestStreak,
    Object? lastSyncDate = _Undefined,
  }) {
    return GamificationProfile(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      financialScore: financialScore ?? this.financialScore,
      level: level ?? this.level,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastSyncDate: lastSyncDate is DateTime?
          ? lastSyncDate
          : this.lastSyncDate,
    );
  }
}

class GamificationProfileUpdateTable
    extends _i1.UpdateTable<GamificationProfileTable> {
  GamificationProfileUpdateTable(super.table);

  _i1.ColumnValue<int, int> userId(int value) => _i1.ColumnValue(
    table.userId,
    value,
  );

  _i1.ColumnValue<int, int> financialScore(int value) => _i1.ColumnValue(
    table.financialScore,
    value,
  );

  _i1.ColumnValue<int, int> level(int value) => _i1.ColumnValue(
    table.level,
    value,
  );

  _i1.ColumnValue<int, int> currentStreak(int value) => _i1.ColumnValue(
    table.currentStreak,
    value,
  );

  _i1.ColumnValue<int, int> longestStreak(int value) => _i1.ColumnValue(
    table.longestStreak,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> lastSyncDate(DateTime? value) =>
      _i1.ColumnValue(
        table.lastSyncDate,
        value,
      );
}

class GamificationProfileTable extends _i1.Table<int?> {
  GamificationProfileTable({super.tableRelation})
    : super(tableName: 'gamification_profile') {
    updateTable = GamificationProfileUpdateTable(this);
    userId = _i1.ColumnInt(
      'userId',
      this,
    );
    financialScore = _i1.ColumnInt(
      'financialScore',
      this,
    );
    level = _i1.ColumnInt(
      'level',
      this,
    );
    currentStreak = _i1.ColumnInt(
      'currentStreak',
      this,
    );
    longestStreak = _i1.ColumnInt(
      'longestStreak',
      this,
    );
    lastSyncDate = _i1.ColumnDateTime(
      'lastSyncDate',
      this,
    );
  }

  late final GamificationProfileUpdateTable updateTable;

  late final _i1.ColumnInt userId;

  late final _i1.ColumnInt financialScore;

  late final _i1.ColumnInt level;

  late final _i1.ColumnInt currentStreak;

  late final _i1.ColumnInt longestStreak;

  late final _i1.ColumnDateTime lastSyncDate;

  @override
  List<_i1.Column> get columns => [
    id,
    userId,
    financialScore,
    level,
    currentStreak,
    longestStreak,
    lastSyncDate,
  ];
}

class GamificationProfileInclude extends _i1.IncludeObject {
  GamificationProfileInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => GamificationProfile.t;
}

class GamificationProfileIncludeList extends _i1.IncludeList {
  GamificationProfileIncludeList._({
    _i1.WhereExpressionBuilder<GamificationProfileTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GamificationProfile.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => GamificationProfile.t;
}

class GamificationProfileRepository {
  const GamificationProfileRepository._();

  /// Returns a list of [GamificationProfile]s matching the given query parameters.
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
  Future<List<GamificationProfile>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GamificationProfileTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GamificationProfileTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GamificationProfileTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GamificationProfile>(
      where: where?.call(GamificationProfile.t),
      orderBy: orderBy?.call(GamificationProfile.t),
      orderByList: orderByList?.call(GamificationProfile.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [GamificationProfile] matching the given query parameters.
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
  Future<GamificationProfile?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GamificationProfileTable>? where,
    int? offset,
    _i1.OrderByBuilder<GamificationProfileTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GamificationProfileTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GamificationProfile>(
      where: where?.call(GamificationProfile.t),
      orderBy: orderBy?.call(GamificationProfile.t),
      orderByList: orderByList?.call(GamificationProfile.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GamificationProfile] by its [id] or null if no such row exists.
  Future<GamificationProfile?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GamificationProfile>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GamificationProfile]s in the list and returns the inserted rows.
  ///
  /// The returned [GamificationProfile]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<GamificationProfile>> insert(
    _i1.DatabaseSession session,
    List<GamificationProfile> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<GamificationProfile>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [GamificationProfile] and returns the inserted row.
  ///
  /// The returned [GamificationProfile] will have its `id` field set.
  Future<GamificationProfile> insertRow(
    _i1.DatabaseSession session,
    GamificationProfile row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<GamificationProfile>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [GamificationProfile]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<GamificationProfile>> update(
    _i1.DatabaseSession session,
    List<GamificationProfile> rows, {
    _i1.ColumnSelections<GamificationProfileTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<GamificationProfile>(
      rows,
      columns: columns?.call(GamificationProfile.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GamificationProfile]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GamificationProfile> updateRow(
    _i1.DatabaseSession session,
    GamificationProfile row, {
    _i1.ColumnSelections<GamificationProfileTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<GamificationProfile>(
      row,
      columns: columns?.call(GamificationProfile.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GamificationProfile] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GamificationProfile?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<GamificationProfileUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<GamificationProfile>(
      id,
      columnValues: columnValues(GamificationProfile.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GamificationProfile]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<GamificationProfile>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<GamificationProfileUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<GamificationProfileTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GamificationProfileTable>? orderBy,
    _i1.OrderByListBuilder<GamificationProfileTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<GamificationProfile>(
      columnValues: columnValues(GamificationProfile.t.updateTable),
      where: where(GamificationProfile.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GamificationProfile.t),
      orderByList: orderByList?.call(GamificationProfile.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [GamificationProfile]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<GamificationProfile>> delete(
    _i1.DatabaseSession session,
    List<GamificationProfile> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<GamificationProfile>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [GamificationProfile].
  Future<GamificationProfile> deleteRow(
    _i1.DatabaseSession session,
    GamificationProfile row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GamificationProfile>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<GamificationProfile>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<GamificationProfileTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<GamificationProfile>(
      where: where(GamificationProfile.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GamificationProfileTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<GamificationProfile>(
      where: where?.call(GamificationProfile.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GamificationProfile] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<GamificationProfileTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GamificationProfile>(
      where: where(GamificationProfile.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
