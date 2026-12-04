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

abstract class RecurringPaymentRequest
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RecurringPaymentRequest._({
    required this.clientId,
    required this.name,
    required this.amount,
    required this.category,
    required this.day,
    required this.enabled,
  });

  factory RecurringPaymentRequest({
    required String clientId,
    required String name,
    required double amount,
    required String category,
    required int day,
    required bool enabled,
  }) = _RecurringPaymentRequestImpl;

  factory RecurringPaymentRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RecurringPaymentRequest(
      clientId: jsonSerialization['clientId'] as String,
      name: jsonSerialization['name'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      category: jsonSerialization['category'] as String,
      day: jsonSerialization['day'] as int,
      enabled: _i1.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
    );
  }

  String clientId;

  String name;

  double amount;

  String category;

  int day;

  bool enabled;

  /// Returns a shallow copy of this [RecurringPaymentRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RecurringPaymentRequest copyWith({
    String? clientId,
    String? name,
    double? amount,
    String? category,
    int? day,
    bool? enabled,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RecurringPaymentRequest',
      'clientId': clientId,
      'name': name,
      'amount': amount,
      'category': category,
      'day': day,
      'enabled': enabled,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RecurringPaymentRequest',
      'clientId': clientId,
      'name': name,
      'amount': amount,
      'category': category,
      'day': day,
      'enabled': enabled,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _RecurringPaymentRequestImpl extends RecurringPaymentRequest {
  _RecurringPaymentRequestImpl({
    required String clientId,
    required String name,
    required double amount,
    required String category,
    required int day,
    required bool enabled,
  }) : super._(
         clientId: clientId,
         name: name,
         amount: amount,
         category: category,
         day: day,
         enabled: enabled,
       );

  /// Returns a shallow copy of this [RecurringPaymentRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RecurringPaymentRequest copyWith({
    String? clientId,
    String? name,
    double? amount,
    String? category,
    int? day,
    bool? enabled,
  }) {
    return RecurringPaymentRequest(
      clientId: clientId ?? this.clientId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      day: day ?? this.day,
      enabled: enabled ?? this.enabled,
    );
  }
}
