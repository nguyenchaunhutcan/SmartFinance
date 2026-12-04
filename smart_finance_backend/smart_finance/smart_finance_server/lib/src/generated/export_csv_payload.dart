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

abstract class ExportCsvPayload
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ExportCsvPayload._({
    required this.userId,
    required this.format,
  });

  factory ExportCsvPayload({
    required int userId,
    required String format,
  }) = _ExportCsvPayloadImpl;

  factory ExportCsvPayload.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExportCsvPayload(
      userId: jsonSerialization['userId'] as int,
      format: jsonSerialization['format'] as String,
    );
  }

  int userId;

  String format;

  /// Returns a shallow copy of this [ExportCsvPayload]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ExportCsvPayload copyWith({
    int? userId,
    String? format,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExportCsvPayload',
      'userId': userId,
      'format': format,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExportCsvPayload',
      'userId': userId,
      'format': format,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ExportCsvPayloadImpl extends ExportCsvPayload {
  _ExportCsvPayloadImpl({
    required int userId,
    required String format,
  }) : super._(
         userId: userId,
         format: format,
       );

  /// Returns a shallow copy of this [ExportCsvPayload]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ExportCsvPayload copyWith({
    int? userId,
    String? format,
  }) {
    return ExportCsvPayload(
      userId: userId ?? this.userId,
      format: format ?? this.format,
    );
  }
}
