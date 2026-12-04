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

abstract class FinanceTransactionDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  FinanceTransactionDto._({
    required this.clientId,
    required this.amount,
    required this.currency,
    required this.type,
    required this.category,
    required this.note,
    required this.occurredAt,
    required this.updatedAt,
    required this.roundUp,
    this.receiptPath,
    this.recurringSourceClientId,
  });

  factory FinanceTransactionDto({
    required String clientId,
    required double amount,
    required String currency,
    required String type,
    required String category,
    required String note,
    required DateTime occurredAt,
    required DateTime updatedAt,
    required double roundUp,
    String? receiptPath,
    String? recurringSourceClientId,
  }) = _FinanceTransactionDtoImpl;

  factory FinanceTransactionDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FinanceTransactionDto(
      clientId: jsonSerialization['clientId'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      currency: jsonSerialization['currency'] as String,
      type: jsonSerialization['type'] as String,
      category: jsonSerialization['category'] as String,
      note: jsonSerialization['note'] as String,
      occurredAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['occurredAt'],
      ),
      updatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      roundUp: (jsonSerialization['roundUp'] as num).toDouble(),
      receiptPath: jsonSerialization['receiptPath'] as String?,
      recurringSourceClientId:
          jsonSerialization['recurringSourceClientId'] as String?,
    );
  }

  String clientId;

  double amount;

  String currency;

  String type;

  String category;

  String note;

  DateTime occurredAt;

  DateTime updatedAt;

  double roundUp;

  String? receiptPath;

  String? recurringSourceClientId;

  /// Returns a shallow copy of this [FinanceTransactionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  FinanceTransactionDto copyWith({
    String? clientId,
    double? amount,
    String? currency,
    String? type,
    String? category,
    String? note,
    DateTime? occurredAt,
    DateTime? updatedAt,
    double? roundUp,
    String? receiptPath,
    String? recurringSourceClientId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FinanceTransactionDto',
      'clientId': clientId,
      'amount': amount,
      'currency': currency,
      'type': type,
      'category': category,
      'note': note,
      'occurredAt': occurredAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'roundUp': roundUp,
      if (receiptPath != null) 'receiptPath': receiptPath,
      if (recurringSourceClientId != null)
        'recurringSourceClientId': recurringSourceClientId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FinanceTransactionDto',
      'clientId': clientId,
      'amount': amount,
      'currency': currency,
      'type': type,
      'category': category,
      'note': note,
      'occurredAt': occurredAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'roundUp': roundUp,
      if (receiptPath != null) 'receiptPath': receiptPath,
      if (recurringSourceClientId != null)
        'recurringSourceClientId': recurringSourceClientId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FinanceTransactionDtoImpl extends FinanceTransactionDto {
  _FinanceTransactionDtoImpl({
    required String clientId,
    required double amount,
    required String currency,
    required String type,
    required String category,
    required String note,
    required DateTime occurredAt,
    required DateTime updatedAt,
    required double roundUp,
    String? receiptPath,
    String? recurringSourceClientId,
  }) : super._(
         clientId: clientId,
         amount: amount,
         currency: currency,
         type: type,
         category: category,
         note: note,
         occurredAt: occurredAt,
         updatedAt: updatedAt,
         roundUp: roundUp,
         receiptPath: receiptPath,
         recurringSourceClientId: recurringSourceClientId,
       );

  /// Returns a shallow copy of this [FinanceTransactionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  FinanceTransactionDto copyWith({
    String? clientId,
    double? amount,
    String? currency,
    String? type,
    String? category,
    String? note,
    DateTime? occurredAt,
    DateTime? updatedAt,
    double? roundUp,
    Object? receiptPath = _Undefined,
    Object? recurringSourceClientId = _Undefined,
  }) {
    return FinanceTransactionDto(
      clientId: clientId ?? this.clientId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      type: type ?? this.type,
      category: category ?? this.category,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      updatedAt: updatedAt ?? this.updatedAt,
      roundUp: roundUp ?? this.roundUp,
      receiptPath: receiptPath is String? ? receiptPath : this.receiptPath,
      recurringSourceClientId: recurringSourceClientId is String?
          ? recurringSourceClientId
          : this.recurringSourceClientId,
    );
  }
}
