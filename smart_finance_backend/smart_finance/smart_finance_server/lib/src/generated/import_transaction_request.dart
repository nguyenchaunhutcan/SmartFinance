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

abstract class ImportTransactionRequest
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ImportTransactionRequest._({
    required this.clientId,
    required this.amount,
    required this.type,
    required this.category,
    required this.note,
    required this.occurredAt,
    required this.updatedAt,
    required this.roundUp,
    this.receiptPath,
  });

  factory ImportTransactionRequest({
    required String clientId,
    required double amount,
    required String type,
    required String category,
    required String note,
    required DateTime occurredAt,
    required DateTime updatedAt,
    required double roundUp,
    String? receiptPath,
  }) = _ImportTransactionRequestImpl;

  factory ImportTransactionRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ImportTransactionRequest(
      clientId: jsonSerialization['clientId'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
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
    );
  }

  String clientId;

  double amount;

  String type;

  String category;

  String note;

  DateTime occurredAt;

  DateTime updatedAt;

  double roundUp;

  String? receiptPath;

  /// Returns a shallow copy of this [ImportTransactionRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ImportTransactionRequest copyWith({
    String? clientId,
    double? amount,
    String? type,
    String? category,
    String? note,
    DateTime? occurredAt,
    DateTime? updatedAt,
    double? roundUp,
    String? receiptPath,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ImportTransactionRequest',
      'clientId': clientId,
      'amount': amount,
      'type': type,
      'category': category,
      'note': note,
      'occurredAt': occurredAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'roundUp': roundUp,
      if (receiptPath != null) 'receiptPath': receiptPath,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ImportTransactionRequest',
      'clientId': clientId,
      'amount': amount,
      'type': type,
      'category': category,
      'note': note,
      'occurredAt': occurredAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'roundUp': roundUp,
      if (receiptPath != null) 'receiptPath': receiptPath,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ImportTransactionRequestImpl extends ImportTransactionRequest {
  _ImportTransactionRequestImpl({
    required String clientId,
    required double amount,
    required String type,
    required String category,
    required String note,
    required DateTime occurredAt,
    required DateTime updatedAt,
    required double roundUp,
    String? receiptPath,
  }) : super._(
         clientId: clientId,
         amount: amount,
         type: type,
         category: category,
         note: note,
         occurredAt: occurredAt,
         updatedAt: updatedAt,
         roundUp: roundUp,
         receiptPath: receiptPath,
       );

  /// Returns a shallow copy of this [ImportTransactionRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ImportTransactionRequest copyWith({
    String? clientId,
    double? amount,
    String? type,
    String? category,
    String? note,
    DateTime? occurredAt,
    DateTime? updatedAt,
    double? roundUp,
    Object? receiptPath = _Undefined,
  }) {
    return ImportTransactionRequest(
      clientId: clientId ?? this.clientId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      updatedAt: updatedAt ?? this.updatedAt,
      roundUp: roundUp ?? this.roundUp,
      receiptPath: receiptPath is String? ? receiptPath : this.receiptPath,
    );
  }
}
