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

abstract class UserBadge implements _i1.SerializableModel {
  UserBadge._({
    this.id,
    required this.userId,
    required this.badgeId,
    required this.badgeName,
    required this.iconUrl,
    required this.earnedDate,
    required this.description,
  });

  factory UserBadge({
    int? id,
    required int userId,
    required String badgeId,
    required String badgeName,
    required String iconUrl,
    required DateTime earnedDate,
    required String description,
  }) = _UserBadgeImpl;

  factory UserBadge.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserBadge(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as int,
      badgeId: jsonSerialization['badgeId'] as String,
      badgeName: jsonSerialization['badgeName'] as String,
      iconUrl: jsonSerialization['iconUrl'] as String,
      earnedDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['earnedDate'],
      ),
      description: jsonSerialization['description'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int userId;

  String badgeId;

  String badgeName;

  String iconUrl;

  DateTime earnedDate;

  String description;

  /// Returns a shallow copy of this [UserBadge]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  UserBadge copyWith({
    int? id,
    int? userId,
    String? badgeId,
    String? badgeName,
    String? iconUrl,
    DateTime? earnedDate,
    String? description,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserBadge',
      if (id != null) 'id': id,
      'userId': userId,
      'badgeId': badgeId,
      'badgeName': badgeName,
      'iconUrl': iconUrl,
      'earnedDate': earnedDate.toJson(),
      'description': description,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserBadgeImpl extends UserBadge {
  _UserBadgeImpl({
    int? id,
    required int userId,
    required String badgeId,
    required String badgeName,
    required String iconUrl,
    required DateTime earnedDate,
    required String description,
  }) : super._(
         id: id,
         userId: userId,
         badgeId: badgeId,
         badgeName: badgeName,
         iconUrl: iconUrl,
         earnedDate: earnedDate,
         description: description,
       );

  /// Returns a shallow copy of this [UserBadge]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  UserBadge copyWith({
    Object? id = _Undefined,
    int? userId,
    String? badgeId,
    String? badgeName,
    String? iconUrl,
    DateTime? earnedDate,
    String? description,
  }) {
    return UserBadge(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      badgeId: badgeId ?? this.badgeId,
      badgeName: badgeName ?? this.badgeName,
      iconUrl: iconUrl ?? this.iconUrl,
      earnedDate: earnedDate ?? this.earnedDate,
      description: description ?? this.description,
    );
  }
}
