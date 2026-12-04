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

abstract class RecurringPaymentDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RecurringPaymentDto._({
    required this.clientId,
    required this.name,
    required this.amount,
    required this.currency,
    required this.category,
    required this.day,
    required this.enabled,
    required this.updatedAt,
  });

  factory RecurringPaymentDto({
    required String clientId,
    required String name,
    required double amount,
    required String currency,
    required String category,
    required int day,
    required bool enabled,
    required DateTime updatedAt,
  }) = _RecurringPaymentDtoImpl;

  factory RecurringPaymentDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return RecurringPaymentDto(
      clientId: jsonSerialization['clientId'] as String,
      name: jsonSerialization['name'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      currency: jsonSerialization['currency'] as String,
      category: jsonSerialization['category'] as String,
      day: jsonSerialization['day'] as int,
      enabled: _i1.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      updatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  String clientId;

  String name;

  double amount;

  String currency;

  String category;

  int day;

  bool enabled;

  DateTime updatedAt;

  /// Returns a shallow copy of this [RecurringPaymentDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RecurringPaymentDto copyWith({
    String? clientId,
    String? name,
    double? amount,
    String? currency,
    String? category,
    int? day,
    bool? enabled,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RecurringPaymentDto',
      'clientId': clientId,
      'name': name,
      'amount': amount,
      'currency': currency,
      'category': category,
      'day': day,
      'enabled': enabled,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RecurringPaymentDto',
      'clientId': clientId,
      'name': name,
      'amount': amount,
      'currency': currency,
      'category': category,
      'day': day,
      'enabled': enabled,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _RecurringPaymentDtoImpl extends RecurringPaymentDto {
  _RecurringPaymentDtoImpl({
    required String clientId,
    required String name,
    required double amount,
    required String currency,
    required String category,
    required int day,
    required bool enabled,
    required DateTime updatedAt,
  }) : super._(
         clientId: clientId,
         name: name,
         amount: amount,
         currency: currency,
         category: category,
         day: day,
         enabled: enabled,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [RecurringPaymentDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RecurringPaymentDto copyWith({
    String? clientId,
    String? name,
    double? amount,
    String? currency,
    String? category,
    int? day,
    bool? enabled,
    DateTime? updatedAt,
  }) {
    return RecurringPaymentDto(
      clientId: clientId ?? this.clientId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      day: day ?? this.day,
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
