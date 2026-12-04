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

abstract class ReceiptUploadTicket
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ReceiptUploadTicket._({
    required this.uploadDescription,
    required this.path,
  });

  factory ReceiptUploadTicket({
    required String uploadDescription,
    required String path,
  }) = _ReceiptUploadTicketImpl;

  factory ReceiptUploadTicket.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReceiptUploadTicket(
      uploadDescription: jsonSerialization['uploadDescription'] as String,
      path: jsonSerialization['path'] as String,
    );
  }

  String uploadDescription;

  String path;

  /// Returns a shallow copy of this [ReceiptUploadTicket]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ReceiptUploadTicket copyWith({
    String? uploadDescription,
    String? path,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReceiptUploadTicket',
      'uploadDescription': uploadDescription,
      'path': path,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReceiptUploadTicket',
      'uploadDescription': uploadDescription,
      'path': path,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ReceiptUploadTicketImpl extends ReceiptUploadTicket {
  _ReceiptUploadTicketImpl({
    required String uploadDescription,
    required String path,
  }) : super._(
         uploadDescription: uploadDescription,
         path: path,
       );

  /// Returns a shallow copy of this [ReceiptUploadTicket]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ReceiptUploadTicket copyWith({
    String? uploadDescription,
    String? path,
  }) {
    return ReceiptUploadTicket(
      uploadDescription: uploadDescription ?? this.uploadDescription,
      path: path ?? this.path,
    );
  }
}
