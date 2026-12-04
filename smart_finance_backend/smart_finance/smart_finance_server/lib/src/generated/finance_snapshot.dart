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
import 'finance_settings_dto.dart' as _i2;
import 'finance_transaction_dto.dart' as _i3;
import 'recurring_payment_dto.dart' as _i4;
import 'package:smart_finance_server/src/generated/protocol.dart' as _i5;

abstract class FinanceSnapshot
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  FinanceSnapshot._({
    required this.settings,
    required this.transactions,
    required this.recurringPayments,
    required this.syncedAt,
  });

  factory FinanceSnapshot({
    required _i2.FinanceSettingsDto settings,
    required List<_i3.FinanceTransactionDto> transactions,
    required List<_i4.RecurringPaymentDto> recurringPayments,
    required DateTime syncedAt,
  }) = _FinanceSnapshotImpl;

  factory FinanceSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return FinanceSnapshot(
      settings: _i5.Protocol().deserialize<_i2.FinanceSettingsDto>(
        jsonSerialization['settings'],
      ),
      transactions: _i5.Protocol().deserialize<List<_i3.FinanceTransactionDto>>(
        jsonSerialization['transactions'],
      ),
      recurringPayments: _i5.Protocol()
          .deserialize<List<_i4.RecurringPaymentDto>>(
            jsonSerialization['recurringPayments'],
          ),
      syncedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['syncedAt'],
      ),
    );
  }

  _i2.FinanceSettingsDto settings;

  List<_i3.FinanceTransactionDto> transactions;

  List<_i4.RecurringPaymentDto> recurringPayments;

  DateTime syncedAt;

  /// Returns a shallow copy of this [FinanceSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  FinanceSnapshot copyWith({
    _i2.FinanceSettingsDto? settings,
    List<_i3.FinanceTransactionDto>? transactions,
    List<_i4.RecurringPaymentDto>? recurringPayments,
    DateTime? syncedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FinanceSnapshot',
      'settings': settings.toJson(),
      'transactions': transactions.toJson(valueToJson: (v) => v.toJson()),
      'recurringPayments': recurringPayments.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'syncedAt': syncedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FinanceSnapshot',
      'settings': settings.toJsonForProtocol(),
      'transactions': transactions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'recurringPayments': recurringPayments.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'syncedAt': syncedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _FinanceSnapshotImpl extends FinanceSnapshot {
  _FinanceSnapshotImpl({
    required _i2.FinanceSettingsDto settings,
    required List<_i3.FinanceTransactionDto> transactions,
    required List<_i4.RecurringPaymentDto> recurringPayments,
    required DateTime syncedAt,
  }) : super._(
         settings: settings,
         transactions: transactions,
         recurringPayments: recurringPayments,
         syncedAt: syncedAt,
       );

  /// Returns a shallow copy of this [FinanceSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  FinanceSnapshot copyWith({
    _i2.FinanceSettingsDto? settings,
    List<_i3.FinanceTransactionDto>? transactions,
    List<_i4.RecurringPaymentDto>? recurringPayments,
    DateTime? syncedAt,
  }) {
    return FinanceSnapshot(
      settings: settings ?? this.settings.copyWith(),
      transactions:
          transactions ?? this.transactions.map((e0) => e0.copyWith()).toList(),
      recurringPayments:
          recurringPayments ??
          this.recurringPayments.map((e0) => e0.copyWith()).toList(),
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }
}
