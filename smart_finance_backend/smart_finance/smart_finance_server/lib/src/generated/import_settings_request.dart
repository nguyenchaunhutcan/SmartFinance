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

abstract class ImportSettingsRequest
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ImportSettingsRequest._({
    required this.monthlyBudget,
    required this.openingBalance,
    required this.savingsBalance,
    required this.roundUpEnabled,
    required this.roundUpUnit,
    required this.budgetAlertEnabled,
    required this.budgetAlertThreshold,
    required this.timezone,
  });

  factory ImportSettingsRequest({
    required double monthlyBudget,
    required double openingBalance,
    required double savingsBalance,
    required bool roundUpEnabled,
    required double roundUpUnit,
    required bool budgetAlertEnabled,
    required double budgetAlertThreshold,
    required String timezone,
  }) = _ImportSettingsRequestImpl;

  factory ImportSettingsRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ImportSettingsRequest(
      monthlyBudget: (jsonSerialization['monthlyBudget'] as num).toDouble(),
      openingBalance: (jsonSerialization['openingBalance'] as num).toDouble(),
      savingsBalance: (jsonSerialization['savingsBalance'] as num).toDouble(),
      roundUpEnabled: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['roundUpEnabled'],
      ),
      roundUpUnit: (jsonSerialization['roundUpUnit'] as num).toDouble(),
      budgetAlertEnabled: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['budgetAlertEnabled'],
      ),
      budgetAlertThreshold: (jsonSerialization['budgetAlertThreshold'] as num)
          .toDouble(),
      timezone: jsonSerialization['timezone'] as String,
    );
  }

  double monthlyBudget;

  double openingBalance;

  double savingsBalance;

  bool roundUpEnabled;

  double roundUpUnit;

  bool budgetAlertEnabled;

  double budgetAlertThreshold;

  String timezone;

  /// Returns a shallow copy of this [ImportSettingsRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ImportSettingsRequest copyWith({
    double? monthlyBudget,
    double? openingBalance,
    double? savingsBalance,
    bool? roundUpEnabled,
    double? roundUpUnit,
    bool? budgetAlertEnabled,
    double? budgetAlertThreshold,
    String? timezone,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ImportSettingsRequest',
      'monthlyBudget': monthlyBudget,
      'openingBalance': openingBalance,
      'savingsBalance': savingsBalance,
      'roundUpEnabled': roundUpEnabled,
      'roundUpUnit': roundUpUnit,
      'budgetAlertEnabled': budgetAlertEnabled,
      'budgetAlertThreshold': budgetAlertThreshold,
      'timezone': timezone,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ImportSettingsRequest',
      'monthlyBudget': monthlyBudget,
      'openingBalance': openingBalance,
      'savingsBalance': savingsBalance,
      'roundUpEnabled': roundUpEnabled,
      'roundUpUnit': roundUpUnit,
      'budgetAlertEnabled': budgetAlertEnabled,
      'budgetAlertThreshold': budgetAlertThreshold,
      'timezone': timezone,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ImportSettingsRequestImpl extends ImportSettingsRequest {
  _ImportSettingsRequestImpl({
    required double monthlyBudget,
    required double openingBalance,
    required double savingsBalance,
    required bool roundUpEnabled,
    required double roundUpUnit,
    required bool budgetAlertEnabled,
    required double budgetAlertThreshold,
    required String timezone,
  }) : super._(
         monthlyBudget: monthlyBudget,
         openingBalance: openingBalance,
         savingsBalance: savingsBalance,
         roundUpEnabled: roundUpEnabled,
         roundUpUnit: roundUpUnit,
         budgetAlertEnabled: budgetAlertEnabled,
         budgetAlertThreshold: budgetAlertThreshold,
         timezone: timezone,
       );

  /// Returns a shallow copy of this [ImportSettingsRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ImportSettingsRequest copyWith({
    double? monthlyBudget,
    double? openingBalance,
    double? savingsBalance,
    bool? roundUpEnabled,
    double? roundUpUnit,
    bool? budgetAlertEnabled,
    double? budgetAlertThreshold,
    String? timezone,
  }) {
    return ImportSettingsRequest(
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      openingBalance: openingBalance ?? this.openingBalance,
      savingsBalance: savingsBalance ?? this.savingsBalance,
      roundUpEnabled: roundUpEnabled ?? this.roundUpEnabled,
      roundUpUnit: roundUpUnit ?? this.roundUpUnit,
      budgetAlertEnabled: budgetAlertEnabled ?? this.budgetAlertEnabled,
      budgetAlertThreshold: budgetAlertThreshold ?? this.budgetAlertThreshold,
      timezone: timezone ?? this.timezone,
    );
  }
}
