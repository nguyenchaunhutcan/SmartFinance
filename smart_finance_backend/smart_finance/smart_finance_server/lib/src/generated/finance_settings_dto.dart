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

abstract class FinanceSettingsDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  FinanceSettingsDto._({
    required this.monthlyBudget,
    required this.openingBalance,
    required this.savingsBalance,
    required this.roundUpEnabled,
    required this.roundUpUnit,
    required this.budgetAlertEnabled,
    required this.budgetAlertThreshold,
    this.lastBudgetAlertMonth,
    required this.timezone,
    required this.updatedAt,
  });

  factory FinanceSettingsDto({
    required double monthlyBudget,
    required double openingBalance,
    required double savingsBalance,
    required bool roundUpEnabled,
    required double roundUpUnit,
    required bool budgetAlertEnabled,
    required double budgetAlertThreshold,
    String? lastBudgetAlertMonth,
    required String timezone,
    required DateTime updatedAt,
  }) = _FinanceSettingsDtoImpl;

  factory FinanceSettingsDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return FinanceSettingsDto(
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
      lastBudgetAlertMonth:
          jsonSerialization['lastBudgetAlertMonth'] as String?,
      timezone: jsonSerialization['timezone'] as String,
      updatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  double monthlyBudget;

  double openingBalance;

  double savingsBalance;

  bool roundUpEnabled;

  double roundUpUnit;

  bool budgetAlertEnabled;

  double budgetAlertThreshold;

  String? lastBudgetAlertMonth;

  String timezone;

  DateTime updatedAt;

  /// Returns a shallow copy of this [FinanceSettingsDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  FinanceSettingsDto copyWith({
    double? monthlyBudget,
    double? openingBalance,
    double? savingsBalance,
    bool? roundUpEnabled,
    double? roundUpUnit,
    bool? budgetAlertEnabled,
    double? budgetAlertThreshold,
    String? lastBudgetAlertMonth,
    String? timezone,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FinanceSettingsDto',
      'monthlyBudget': monthlyBudget,
      'openingBalance': openingBalance,
      'savingsBalance': savingsBalance,
      'roundUpEnabled': roundUpEnabled,
      'roundUpUnit': roundUpUnit,
      'budgetAlertEnabled': budgetAlertEnabled,
      'budgetAlertThreshold': budgetAlertThreshold,
      if (lastBudgetAlertMonth != null)
        'lastBudgetAlertMonth': lastBudgetAlertMonth,
      'timezone': timezone,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FinanceSettingsDto',
      'monthlyBudget': monthlyBudget,
      'openingBalance': openingBalance,
      'savingsBalance': savingsBalance,
      'roundUpEnabled': roundUpEnabled,
      'roundUpUnit': roundUpUnit,
      'budgetAlertEnabled': budgetAlertEnabled,
      'budgetAlertThreshold': budgetAlertThreshold,
      if (lastBudgetAlertMonth != null)
        'lastBudgetAlertMonth': lastBudgetAlertMonth,
      'timezone': timezone,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FinanceSettingsDtoImpl extends FinanceSettingsDto {
  _FinanceSettingsDtoImpl({
    required double monthlyBudget,
    required double openingBalance,
    required double savingsBalance,
    required bool roundUpEnabled,
    required double roundUpUnit,
    required bool budgetAlertEnabled,
    required double budgetAlertThreshold,
    String? lastBudgetAlertMonth,
    required String timezone,
    required DateTime updatedAt,
  }) : super._(
         monthlyBudget: monthlyBudget,
         openingBalance: openingBalance,
         savingsBalance: savingsBalance,
         roundUpEnabled: roundUpEnabled,
         roundUpUnit: roundUpUnit,
         budgetAlertEnabled: budgetAlertEnabled,
         budgetAlertThreshold: budgetAlertThreshold,
         lastBudgetAlertMonth: lastBudgetAlertMonth,
         timezone: timezone,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [FinanceSettingsDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  FinanceSettingsDto copyWith({
    double? monthlyBudget,
    double? openingBalance,
    double? savingsBalance,
    bool? roundUpEnabled,
    double? roundUpUnit,
    bool? budgetAlertEnabled,
    double? budgetAlertThreshold,
    Object? lastBudgetAlertMonth = _Undefined,
    String? timezone,
    DateTime? updatedAt,
  }) {
    return FinanceSettingsDto(
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      openingBalance: openingBalance ?? this.openingBalance,
      savingsBalance: savingsBalance ?? this.savingsBalance,
      roundUpEnabled: roundUpEnabled ?? this.roundUpEnabled,
      roundUpUnit: roundUpUnit ?? this.roundUpUnit,
      budgetAlertEnabled: budgetAlertEnabled ?? this.budgetAlertEnabled,
      budgetAlertThreshold: budgetAlertThreshold ?? this.budgetAlertThreshold,
      lastBudgetAlertMonth: lastBudgetAlertMonth is String?
          ? lastBudgetAlertMonth
          : this.lastBudgetAlertMonth,
      timezone: timezone ?? this.timezone,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
