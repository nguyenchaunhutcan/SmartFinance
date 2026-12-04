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
import 'package:smart_finance_server/src/generated/protocol.dart' as _i2;

abstract class AnalyticsSummary
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AnalyticsSummary._({
    required this.monthYear,
    required this.totalExpense,
    required this.totalIncome,
    required this.totalSaved,
    required this.totalTransactions,
    this.topExpenseCategory,
    required this.categoryBreakdown,
  });

  factory AnalyticsSummary({
    required String monthYear,
    required double totalExpense,
    required double totalIncome,
    required double totalSaved,
    required int totalTransactions,
    String? topExpenseCategory,
    required Map<String, double> categoryBreakdown,
  }) = _AnalyticsSummaryImpl;

  factory AnalyticsSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return AnalyticsSummary(
      monthYear: jsonSerialization['monthYear'] as String,
      totalExpense: (jsonSerialization['totalExpense'] as num).toDouble(),
      totalIncome: (jsonSerialization['totalIncome'] as num).toDouble(),
      totalSaved: (jsonSerialization['totalSaved'] as num).toDouble(),
      totalTransactions: jsonSerialization['totalTransactions'] as int,
      topExpenseCategory: jsonSerialization['topExpenseCategory'] as String?,
      categoryBreakdown: _i2.Protocol().deserialize<Map<String, double>>(
        jsonSerialization['categoryBreakdown'],
      ),
    );
  }

  String monthYear;

  double totalExpense;

  double totalIncome;

  double totalSaved;

  int totalTransactions;

  String? topExpenseCategory;

  Map<String, double> categoryBreakdown;

  /// Returns a shallow copy of this [AnalyticsSummary]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AnalyticsSummary copyWith({
    String? monthYear,
    double? totalExpense,
    double? totalIncome,
    double? totalSaved,
    int? totalTransactions,
    String? topExpenseCategory,
    Map<String, double>? categoryBreakdown,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AnalyticsSummary',
      'monthYear': monthYear,
      'totalExpense': totalExpense,
      'totalIncome': totalIncome,
      'totalSaved': totalSaved,
      'totalTransactions': totalTransactions,
      if (topExpenseCategory != null) 'topExpenseCategory': topExpenseCategory,
      'categoryBreakdown': categoryBreakdown.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AnalyticsSummary',
      'monthYear': monthYear,
      'totalExpense': totalExpense,
      'totalIncome': totalIncome,
      'totalSaved': totalSaved,
      'totalTransactions': totalTransactions,
      if (topExpenseCategory != null) 'topExpenseCategory': topExpenseCategory,
      'categoryBreakdown': categoryBreakdown.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AnalyticsSummaryImpl extends AnalyticsSummary {
  _AnalyticsSummaryImpl({
    required String monthYear,
    required double totalExpense,
    required double totalIncome,
    required double totalSaved,
    required int totalTransactions,
    String? topExpenseCategory,
    required Map<String, double> categoryBreakdown,
  }) : super._(
         monthYear: monthYear,
         totalExpense: totalExpense,
         totalIncome: totalIncome,
         totalSaved: totalSaved,
         totalTransactions: totalTransactions,
         topExpenseCategory: topExpenseCategory,
         categoryBreakdown: categoryBreakdown,
       );

  /// Returns a shallow copy of this [AnalyticsSummary]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AnalyticsSummary copyWith({
    String? monthYear,
    double? totalExpense,
    double? totalIncome,
    double? totalSaved,
    int? totalTransactions,
    Object? topExpenseCategory = _Undefined,
    Map<String, double>? categoryBreakdown,
  }) {
    return AnalyticsSummary(
      monthYear: monthYear ?? this.monthYear,
      totalExpense: totalExpense ?? this.totalExpense,
      totalIncome: totalIncome ?? this.totalIncome,
      totalSaved: totalSaved ?? this.totalSaved,
      totalTransactions: totalTransactions ?? this.totalTransactions,
      topExpenseCategory: topExpenseCategory is String?
          ? topExpenseCategory
          : this.topExpenseCategory,
      categoryBreakdown:
          categoryBreakdown ??
          this.categoryBreakdown.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
    );
  }
}
