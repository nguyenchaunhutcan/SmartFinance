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
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'analytics_summary.dart' as _i2;
import 'create_finance_transaction_request.dart' as _i3;
import 'export_csv_payload.dart' as _i4;
import 'finance_settings_dto.dart' as _i5;
import 'finance_snapshot.dart' as _i6;
import 'finance_transaction_dto.dart' as _i7;
import 'gamification_profile.dart' as _i8;
import 'greetings/greeting.dart' as _i9;
import 'import_local_snapshot_request.dart' as _i10;
import 'import_local_snapshot_result.dart' as _i11;
import 'import_recurring_request.dart' as _i12;
import 'import_settings_request.dart' as _i13;
import 'import_transaction_request.dart' as _i14;
import 'nightly_scoring_payload.dart' as _i15;
import 'receipt_upload_ticket.dart' as _i16;
import 'recurring_payment_dto.dart' as _i17;
import 'recurring_payment_request.dart' as _i18;
import 'update_finance_settings_request.dart' as _i19;
import 'user_badge.dart' as _i20;
import 'package:smart_finance_client/src/protocol/user_badge.dart' as _i21;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i22;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i23;
export 'analytics_summary.dart';
export 'create_finance_transaction_request.dart';
export 'export_csv_payload.dart';
export 'finance_settings_dto.dart';
export 'finance_snapshot.dart';
export 'finance_transaction_dto.dart';
export 'gamification_profile.dart';
export 'greetings/greeting.dart';
export 'import_local_snapshot_request.dart';
export 'import_local_snapshot_result.dart';
export 'import_recurring_request.dart';
export 'import_settings_request.dart';
export 'import_transaction_request.dart';
export 'nightly_scoring_payload.dart';
export 'receipt_upload_ticket.dart';
export 'recurring_payment_dto.dart';
export 'recurring_payment_request.dart';
export 'update_finance_settings_request.dart';
export 'user_badge.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AnalyticsSummary) {
      return _i2.AnalyticsSummary.fromJson(data) as T;
    }
    if (t == _i3.CreateFinanceTransactionRequest) {
      return _i3.CreateFinanceTransactionRequest.fromJson(data) as T;
    }
    if (t == _i4.ExportCsvPayload) {
      return _i4.ExportCsvPayload.fromJson(data) as T;
    }
    if (t == _i5.FinanceSettingsDto) {
      return _i5.FinanceSettingsDto.fromJson(data) as T;
    }
    if (t == _i6.FinanceSnapshot) {
      return _i6.FinanceSnapshot.fromJson(data) as T;
    }
    if (t == _i7.FinanceTransactionDto) {
      return _i7.FinanceTransactionDto.fromJson(data) as T;
    }
    if (t == _i8.GamificationProfile) {
      return _i8.GamificationProfile.fromJson(data) as T;
    }
    if (t == _i9.Greeting) {
      return _i9.Greeting.fromJson(data) as T;
    }
    if (t == _i10.ImportLocalSnapshotRequest) {
      return _i10.ImportLocalSnapshotRequest.fromJson(data) as T;
    }
    if (t == _i11.ImportLocalSnapshotResult) {
      return _i11.ImportLocalSnapshotResult.fromJson(data) as T;
    }
    if (t == _i12.ImportRecurringRequest) {
      return _i12.ImportRecurringRequest.fromJson(data) as T;
    }
    if (t == _i13.ImportSettingsRequest) {
      return _i13.ImportSettingsRequest.fromJson(data) as T;
    }
    if (t == _i14.ImportTransactionRequest) {
      return _i14.ImportTransactionRequest.fromJson(data) as T;
    }
    if (t == _i15.NightlyScoringPayload) {
      return _i15.NightlyScoringPayload.fromJson(data) as T;
    }
    if (t == _i16.ReceiptUploadTicket) {
      return _i16.ReceiptUploadTicket.fromJson(data) as T;
    }
    if (t == _i17.RecurringPaymentDto) {
      return _i17.RecurringPaymentDto.fromJson(data) as T;
    }
    if (t == _i18.RecurringPaymentRequest) {
      return _i18.RecurringPaymentRequest.fromJson(data) as T;
    }
    if (t == _i19.UpdateFinanceSettingsRequest) {
      return _i19.UpdateFinanceSettingsRequest.fromJson(data) as T;
    }
    if (t == _i20.UserBadge) {
      return _i20.UserBadge.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AnalyticsSummary?>()) {
      return (data != null ? _i2.AnalyticsSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.CreateFinanceTransactionRequest?>()) {
      return (data != null
              ? _i3.CreateFinanceTransactionRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i4.ExportCsvPayload?>()) {
      return (data != null ? _i4.ExportCsvPayload.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.FinanceSettingsDto?>()) {
      return (data != null ? _i5.FinanceSettingsDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.FinanceSnapshot?>()) {
      return (data != null ? _i6.FinanceSnapshot.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.FinanceTransactionDto?>()) {
      return (data != null ? _i7.FinanceTransactionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i8.GamificationProfile?>()) {
      return (data != null ? _i8.GamificationProfile.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i9.Greeting?>()) {
      return (data != null ? _i9.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.ImportLocalSnapshotRequest?>()) {
      return (data != null
              ? _i10.ImportLocalSnapshotRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i11.ImportLocalSnapshotResult?>()) {
      return (data != null
              ? _i11.ImportLocalSnapshotResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i12.ImportRecurringRequest?>()) {
      return (data != null ? _i12.ImportRecurringRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i13.ImportSettingsRequest?>()) {
      return (data != null ? _i13.ImportSettingsRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i14.ImportTransactionRequest?>()) {
      return (data != null
              ? _i14.ImportTransactionRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i15.NightlyScoringPayload?>()) {
      return (data != null ? _i15.NightlyScoringPayload.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i16.ReceiptUploadTicket?>()) {
      return (data != null ? _i16.ReceiptUploadTicket.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i17.RecurringPaymentDto?>()) {
      return (data != null ? _i17.RecurringPaymentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i18.RecurringPaymentRequest?>()) {
      return (data != null ? _i18.RecurringPaymentRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i19.UpdateFinanceSettingsRequest?>()) {
      return (data != null
              ? _i19.UpdateFinanceSettingsRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i20.UserBadge?>()) {
      return (data != null ? _i20.UserBadge.fromJson(data) : null) as T;
    }
    if (t == Map<String, double>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<double>(v)),
          )
          as T;
    }
    if (t == List<_i7.FinanceTransactionDto>) {
      return (data as List)
              .map((e) => deserialize<_i7.FinanceTransactionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i17.RecurringPaymentDto>) {
      return (data as List)
              .map((e) => deserialize<_i17.RecurringPaymentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i14.ImportTransactionRequest>) {
      return (data as List)
              .map((e) => deserialize<_i14.ImportTransactionRequest>(e))
              .toList()
          as T;
    }
    if (t == List<_i12.ImportRecurringRequest>) {
      return (data as List)
              .map((e) => deserialize<_i12.ImportRecurringRequest>(e))
              .toList()
          as T;
    }
    if (t == Map<String, double>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<double>(v)),
          )
          as T;
    }
    if (t == List<_i21.UserBadge>) {
      return (data as List).map((e) => deserialize<_i21.UserBadge>(e)).toList()
          as T;
    }
    try {
      return _i22.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i23.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AnalyticsSummary => 'AnalyticsSummary',
      _i3.CreateFinanceTransactionRequest => 'CreateFinanceTransactionRequest',
      _i4.ExportCsvPayload => 'ExportCsvPayload',
      _i5.FinanceSettingsDto => 'FinanceSettingsDto',
      _i6.FinanceSnapshot => 'FinanceSnapshot',
      _i7.FinanceTransactionDto => 'FinanceTransactionDto',
      _i8.GamificationProfile => 'GamificationProfile',
      _i9.Greeting => 'Greeting',
      _i10.ImportLocalSnapshotRequest => 'ImportLocalSnapshotRequest',
      _i11.ImportLocalSnapshotResult => 'ImportLocalSnapshotResult',
      _i12.ImportRecurringRequest => 'ImportRecurringRequest',
      _i13.ImportSettingsRequest => 'ImportSettingsRequest',
      _i14.ImportTransactionRequest => 'ImportTransactionRequest',
      _i15.NightlyScoringPayload => 'NightlyScoringPayload',
      _i16.ReceiptUploadTicket => 'ReceiptUploadTicket',
      _i17.RecurringPaymentDto => 'RecurringPaymentDto',
      _i18.RecurringPaymentRequest => 'RecurringPaymentRequest',
      _i19.UpdateFinanceSettingsRequest => 'UpdateFinanceSettingsRequest',
      _i20.UserBadge => 'UserBadge',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'smart_finance.',
        '',
      );
    }

    switch (data) {
      case _i2.AnalyticsSummary():
        return 'AnalyticsSummary';
      case _i3.CreateFinanceTransactionRequest():
        return 'CreateFinanceTransactionRequest';
      case _i4.ExportCsvPayload():
        return 'ExportCsvPayload';
      case _i5.FinanceSettingsDto():
        return 'FinanceSettingsDto';
      case _i6.FinanceSnapshot():
        return 'FinanceSnapshot';
      case _i7.FinanceTransactionDto():
        return 'FinanceTransactionDto';
      case _i8.GamificationProfile():
        return 'GamificationProfile';
      case _i9.Greeting():
        return 'Greeting';
      case _i10.ImportLocalSnapshotRequest():
        return 'ImportLocalSnapshotRequest';
      case _i11.ImportLocalSnapshotResult():
        return 'ImportLocalSnapshotResult';
      case _i12.ImportRecurringRequest():
        return 'ImportRecurringRequest';
      case _i13.ImportSettingsRequest():
        return 'ImportSettingsRequest';
      case _i14.ImportTransactionRequest():
        return 'ImportTransactionRequest';
      case _i15.NightlyScoringPayload():
        return 'NightlyScoringPayload';
      case _i16.ReceiptUploadTicket():
        return 'ReceiptUploadTicket';
      case _i17.RecurringPaymentDto():
        return 'RecurringPaymentDto';
      case _i18.RecurringPaymentRequest():
        return 'RecurringPaymentRequest';
      case _i19.UpdateFinanceSettingsRequest():
        return 'UpdateFinanceSettingsRequest';
      case _i20.UserBadge():
        return 'UserBadge';
    }
    className = _i22.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i23.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AnalyticsSummary') {
      return deserialize<_i2.AnalyticsSummary>(data['data']);
    }
    if (dataClassName == 'CreateFinanceTransactionRequest') {
      return deserialize<_i3.CreateFinanceTransactionRequest>(data['data']);
    }
    if (dataClassName == 'ExportCsvPayload') {
      return deserialize<_i4.ExportCsvPayload>(data['data']);
    }
    if (dataClassName == 'FinanceSettingsDto') {
      return deserialize<_i5.FinanceSettingsDto>(data['data']);
    }
    if (dataClassName == 'FinanceSnapshot') {
      return deserialize<_i6.FinanceSnapshot>(data['data']);
    }
    if (dataClassName == 'FinanceTransactionDto') {
      return deserialize<_i7.FinanceTransactionDto>(data['data']);
    }
    if (dataClassName == 'GamificationProfile') {
      return deserialize<_i8.GamificationProfile>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i9.Greeting>(data['data']);
    }
    if (dataClassName == 'ImportLocalSnapshotRequest') {
      return deserialize<_i10.ImportLocalSnapshotRequest>(data['data']);
    }
    if (dataClassName == 'ImportLocalSnapshotResult') {
      return deserialize<_i11.ImportLocalSnapshotResult>(data['data']);
    }
    if (dataClassName == 'ImportRecurringRequest') {
      return deserialize<_i12.ImportRecurringRequest>(data['data']);
    }
    if (dataClassName == 'ImportSettingsRequest') {
      return deserialize<_i13.ImportSettingsRequest>(data['data']);
    }
    if (dataClassName == 'ImportTransactionRequest') {
      return deserialize<_i14.ImportTransactionRequest>(data['data']);
    }
    if (dataClassName == 'NightlyScoringPayload') {
      return deserialize<_i15.NightlyScoringPayload>(data['data']);
    }
    if (dataClassName == 'ReceiptUploadTicket') {
      return deserialize<_i16.ReceiptUploadTicket>(data['data']);
    }
    if (dataClassName == 'RecurringPaymentDto') {
      return deserialize<_i17.RecurringPaymentDto>(data['data']);
    }
    if (dataClassName == 'RecurringPaymentRequest') {
      return deserialize<_i18.RecurringPaymentRequest>(data['data']);
    }
    if (dataClassName == 'UpdateFinanceSettingsRequest') {
      return deserialize<_i19.UpdateFinanceSettingsRequest>(data['data']);
    }
    if (dataClassName == 'UserBadge') {
      return deserialize<_i20.UserBadge>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i22.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i23.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _i22.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i23.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
