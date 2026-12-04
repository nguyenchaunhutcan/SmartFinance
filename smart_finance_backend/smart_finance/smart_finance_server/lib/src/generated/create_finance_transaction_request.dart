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

abstract class CreateFinanceTransactionRequest
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CreateFinanceTransactionRequest._({
    required this.clientId,
    required this.amount,
    required this.type,
    required this.category,
    required this.note,
    required this.roundUp,
    this.occurredAt,
  });

  factory CreateFinanceTransactionRequest({
    required String clientId,
    required double amount,
    required String type,
    required String category,
    required String note,
    required double roundUp,
    DateTime? occurredAt,
  }) = _CreateFinanceTransactionRequestImpl;

  factory CreateFinanceTransactionRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CreateFinanceTransactionRequest(
      clientId: jsonSerialization['clientId'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      type: jsonSerialization['type'] as String,
      category: jsonSerialization['category'] as String,
      note: jsonSerialization['note'] as String,
      roundUp: (jsonSerialization['roundUp'] as num).toDouble(),
      occurredAt: jsonSerialization['occurredAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['occurredAt']),
    );
  }

  String clientId;

  double amount;

  String type;

  String category;

  String note;

  double roundUp;

  DateTime? occurredAt;

  /// Returns a shallow copy of this [CreateFinanceTransactionRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CreateFinanceTransactionRequest copyWith({
    String? clientId,
    double? amount,
    String? type,
    String? category,
    String? note,
    double? roundUp,
    DateTime? occurredAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreateFinanceTransactionRequest',
      'clientId': clientId,
      'amount': amount,
      'type': type,
      'category': category,
      'note': note,
      'roundUp': roundUp,
      if (occurredAt != null) 'occurredAt': occurredAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreateFinanceTransactionRequest',
      'clientId': clientId,
      'amount': amount,
      'type': type,
      'category': category,
      'note': note,
      'roundUp': roundUp,
      if (occurredAt != null) 'occurredAt': occurredAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CreateFinanceTransactionRequestImpl
    extends CreateFinanceTransactionRequest {
  _CreateFinanceTransactionRequestImpl({
    required String clientId,
    required double amount,
    required String type,
    required String category,
    required String note,
    required double roundUp,
    DateTime? occurredAt,
  }) : super._(
         clientId: clientId,
         amount: amount,
         type: type,
         category: category,
         note: note,
         roundUp: roundUp,
         occurredAt: occurredAt,
       );

  /// Returns a shallow copy of this [CreateFinanceTransactionRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CreateFinanceTransactionRequest copyWith({
    String? clientId,
    double? amount,
    String? type,
    String? category,
    String? note,
    double? roundUp,
    Object? occurredAt = _Undefined,
  }) {
    return CreateFinanceTransactionRequest(
      clientId: clientId ?? this.clientId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      note: note ?? this.note,
      roundUp: roundUp ?? this.roundUp,
      occurredAt: occurredAt is DateTime? ? occurredAt : this.occurredAt,
    );
  }
}
