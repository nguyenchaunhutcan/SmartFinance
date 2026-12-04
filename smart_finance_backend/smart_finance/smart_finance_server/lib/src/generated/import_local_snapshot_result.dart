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
import 'finance_snapshot.dart' as _i2;
import 'package:smart_finance_server/src/generated/protocol.dart' as _i3;

abstract class ImportLocalSnapshotResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ImportLocalSnapshotResult._({
    required this.snapshot,
    required this.imported,
    required this.skippedReceiptCount,
  });

  factory ImportLocalSnapshotResult({
    required _i2.FinanceSnapshot snapshot,
    required bool imported,
    required int skippedReceiptCount,
  }) = _ImportLocalSnapshotResultImpl;

  factory ImportLocalSnapshotResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ImportLocalSnapshotResult(
      snapshot: _i3.Protocol().deserialize<_i2.FinanceSnapshot>(
        jsonSerialization['snapshot'],
      ),
      imported: _i1.BoolJsonExtension.fromJson(jsonSerialization['imported']),
      skippedReceiptCount: jsonSerialization['skippedReceiptCount'] as int,
    );
  }

  _i2.FinanceSnapshot snapshot;

  bool imported;

  int skippedReceiptCount;

  /// Returns a shallow copy of this [ImportLocalSnapshotResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ImportLocalSnapshotResult copyWith({
    _i2.FinanceSnapshot? snapshot,
    bool? imported,
    int? skippedReceiptCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ImportLocalSnapshotResult',
      'snapshot': snapshot.toJson(),
      'imported': imported,
      'skippedReceiptCount': skippedReceiptCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ImportLocalSnapshotResult',
      'snapshot': snapshot.toJsonForProtocol(),
      'imported': imported,
      'skippedReceiptCount': skippedReceiptCount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ImportLocalSnapshotResultImpl extends ImportLocalSnapshotResult {
  _ImportLocalSnapshotResultImpl({
    required _i2.FinanceSnapshot snapshot,
    required bool imported,
    required int skippedReceiptCount,
  }) : super._(
         snapshot: snapshot,
         imported: imported,
         skippedReceiptCount: skippedReceiptCount,
       );

  /// Returns a shallow copy of this [ImportLocalSnapshotResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ImportLocalSnapshotResult copyWith({
    _i2.FinanceSnapshot? snapshot,
    bool? imported,
    int? skippedReceiptCount,
  }) {
    return ImportLocalSnapshotResult(
      snapshot: snapshot ?? this.snapshot.copyWith(),
      imported: imported ?? this.imported,
      skippedReceiptCount: skippedReceiptCount ?? this.skippedReceiptCount,
    );
  }
}
