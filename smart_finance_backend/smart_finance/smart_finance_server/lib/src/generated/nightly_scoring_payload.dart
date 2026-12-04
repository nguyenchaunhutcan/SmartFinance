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

abstract class NightlyScoringPayload
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  NightlyScoringPayload._({required this.executionDate});

  factory NightlyScoringPayload({required DateTime executionDate}) =
      _NightlyScoringPayloadImpl;

  factory NightlyScoringPayload.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return NightlyScoringPayload(
      executionDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['executionDate'],
      ),
    );
  }

  DateTime executionDate;

  /// Returns a shallow copy of this [NightlyScoringPayload]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  NightlyScoringPayload copyWith({DateTime? executionDate});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NightlyScoringPayload',
      'executionDate': executionDate.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'NightlyScoringPayload',
      'executionDate': executionDate.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _NightlyScoringPayloadImpl extends NightlyScoringPayload {
  _NightlyScoringPayloadImpl({required DateTime executionDate})
    : super._(executionDate: executionDate);

  /// Returns a shallow copy of this [NightlyScoringPayload]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  NightlyScoringPayload copyWith({DateTime? executionDate}) {
    return NightlyScoringPayload(
      executionDate: executionDate ?? this.executionDate,
    );
  }
}
