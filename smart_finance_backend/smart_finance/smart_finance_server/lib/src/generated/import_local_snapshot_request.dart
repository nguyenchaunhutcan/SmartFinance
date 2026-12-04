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
import 'import_settings_request.dart' as _i2;
import 'import_transaction_request.dart' as _i3;
import 'import_recurring_request.dart' as _i4;
import 'package:smart_finance_server/src/generated/protocol.dart' as _i5;

abstract class ImportLocalSnapshotRequest
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ImportLocalSnapshotRequest._({
    required this.sourceHash,
    required this.settings,
    required this.transactions,
    required this.recurring,
  });

  factory ImportLocalSnapshotRequest({
    required String sourceHash,
    required _i2.ImportSettingsRequest settings,
    required List<_i3.ImportTransactionRequest> transactions,
    required List<_i4.ImportRecurringRequest> recurring,
  }) = _ImportLocalSnapshotRequestImpl;

  factory ImportLocalSnapshotRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ImportLocalSnapshotRequest(
      sourceHash: jsonSerialization['sourceHash'] as String,
      settings: _i5.Protocol().deserialize<_i2.ImportSettingsRequest>(
        jsonSerialization['settings'],
      ),
      transactions: _i5.Protocol()
          .deserialize<List<_i3.ImportTransactionRequest>>(
            jsonSerialization['transactions'],
          ),
      recurring: _i5.Protocol().deserialize<List<_i4.ImportRecurringRequest>>(
        jsonSerialization['recurring'],
      ),
    );
  }

  String sourceHash;

  _i2.ImportSettingsRequest settings;

  List<_i3.ImportTransactionRequest> transactions;

  List<_i4.ImportRecurringRequest> recurring;

  /// Returns a shallow copy of this [ImportLocalSnapshotRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ImportLocalSnapshotRequest copyWith({
    String? sourceHash,
    _i2.ImportSettingsRequest? settings,
    List<_i3.ImportTransactionRequest>? transactions,
    List<_i4.ImportRecurringRequest>? recurring,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ImportLocalSnapshotRequest',
      'sourceHash': sourceHash,
      'settings': settings.toJson(),
      'transactions': transactions.toJson(valueToJson: (v) => v.toJson()),
      'recurring': recurring.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ImportLocalSnapshotRequest',
      'sourceHash': sourceHash,
      'settings': settings.toJsonForProtocol(),
      'transactions': transactions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'recurring': recurring.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ImportLocalSnapshotRequestImpl extends ImportLocalSnapshotRequest {
  _ImportLocalSnapshotRequestImpl({
    required String sourceHash,
    required _i2.ImportSettingsRequest settings,
    required List<_i3.ImportTransactionRequest> transactions,
    required List<_i4.ImportRecurringRequest> recurring,
  }) : super._(
         sourceHash: sourceHash,
         settings: settings,
         transactions: transactions,
         recurring: recurring,
       );

  /// Returns a shallow copy of this [ImportLocalSnapshotRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ImportLocalSnapshotRequest copyWith({
    String? sourceHash,
    _i2.ImportSettingsRequest? settings,
    List<_i3.ImportTransactionRequest>? transactions,
    List<_i4.ImportRecurringRequest>? recurring,
  }) {
    return ImportLocalSnapshotRequest(
      sourceHash: sourceHash ?? this.sourceHash,
      settings: settings ?? this.settings.copyWith(),
      transactions:
          transactions ?? this.transactions.map((e0) => e0.copyWith()).toList(),
      recurring:
          recurring ?? this.recurring.map((e0) => e0.copyWith()).toList(),
    );
  }
}
