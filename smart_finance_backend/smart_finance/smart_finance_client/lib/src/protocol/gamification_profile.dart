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
import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class GamificationProfile implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int userId;

  int financialScore;

  int level;

  int currentStreak;

  int longestStreak;

  DateTime? lastSyncDate;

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
