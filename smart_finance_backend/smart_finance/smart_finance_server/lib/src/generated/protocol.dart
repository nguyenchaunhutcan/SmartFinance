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
import 'package:serverpod/protocol.dart' as _i2;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i3;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i4;
import 'analytics_summary.dart' as _i5;
import 'create_finance_transaction_request.dart' as _i6;
import 'export_csv_payload.dart' as _i7;
import 'finance_settings_dto.dart' as _i8;
import 'finance_snapshot.dart' as _i9;
import 'finance_transaction_dto.dart' as _i10;
import 'gamification_profile.dart' as _i11;
import 'greetings/greeting.dart' as _i12;
import 'import_local_snapshot_request.dart' as _i13;
import 'import_local_snapshot_result.dart' as _i14;
import 'import_recurring_request.dart' as _i15;
import 'import_settings_request.dart' as _i16;
import 'import_transaction_request.dart' as _i17;
import 'nightly_scoring_payload.dart' as _i18;
import 'receipt_upload_ticket.dart' as _i19;
import 'recurring_payment_dto.dart' as _i20;
import 'recurring_payment_request.dart' as _i21;
import 'update_finance_settings_request.dart' as _i22;
import 'user_badge.dart' as _i23;
import 'package:smart_finance_server/src/generated/user_badge.dart' as _i24;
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

class Protocol extends _i1.SerializationManagerServer {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static final List<_i2.TableDefinition> targetTableDefinitions = [
    _i2.TableDefinition(
      name: 'gamification_profile',
      dartName: 'GamificationProfile',
      schema: 'public',
      module: 'smart_finance',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'gamification_profile_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'userId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'financialScore',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'level',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'currentStreak',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'longestStreak',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'lastSyncDate',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'gamification_profile_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'user_badge',
      dartName: 'UserBadge',
      schema: 'public',
      module: 'smart_finance',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'user_badge_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'userId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'badgeId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'badgeName',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'iconUrl',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'earnedDate',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'description',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'user_badge_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
      ],
      managed: true,
    ),
    ..._i3.Protocol.targetTableDefinitions,
    ..._i4.Protocol.targetTableDefinitions,
    ..._i2.Protocol.targetTableDefinitions,
  ];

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

    if (t == _i5.AnalyticsSummary) {
      return _i5.AnalyticsSummary.fromJson(data) as T;
    }
    if (t == _i6.CreateFinanceTransactionRequest) {
      return _i6.CreateFinanceTransactionRequest.fromJson(data) as T;
    }
    if (t == _i7.ExportCsvPayload) {
      return _i7.ExportCsvPayload.fromJson(data) as T;
    }
    if (t == _i8.FinanceSettingsDto) {
      return _i8.FinanceSettingsDto.fromJson(data) as T;
    }
    if (t == _i9.FinanceSnapshot) {
      return _i9.FinanceSnapshot.fromJson(data) as T;
    }
    if (t == _i10.FinanceTransactionDto) {
      return _i10.FinanceTransactionDto.fromJson(data) as T;
    }
    if (t == _i11.GamificationProfile) {
      return _i11.GamificationProfile.fromJson(data) as T;
    }
    if (t == _i12.Greeting) {
      return _i12.Greeting.fromJson(data) as T;
    }
    if (t == _i13.ImportLocalSnapshotRequest) {
      return _i13.ImportLocalSnapshotRequest.fromJson(data) as T;
    }
    if (t == _i14.ImportLocalSnapshotResult) {
      return _i14.ImportLocalSnapshotResult.fromJson(data) as T;
    }
    if (t == _i15.ImportRecurringRequest) {
      return _i15.ImportRecurringRequest.fromJson(data) as T;
    }
    if (t == _i16.ImportSettingsRequest) {
      return _i16.ImportSettingsRequest.fromJson(data) as T;
    }
    if (t == _i17.ImportTransactionRequest) {
      return _i17.ImportTransactionRequest.fromJson(data) as T;
    }
    if (t == _i18.NightlyScoringPayload) {
      return _i18.NightlyScoringPayload.fromJson(data) as T;
    }
    if (t == _i19.ReceiptUploadTicket) {
      return _i19.ReceiptUploadTicket.fromJson(data) as T;
    }
    if (t == _i20.RecurringPaymentDto) {
      return _i20.RecurringPaymentDto.fromJson(data) as T;
    }
    if (t == _i21.RecurringPaymentRequest) {
      return _i21.RecurringPaymentRequest.fromJson(data) as T;
    }
    if (t == _i22.UpdateFinanceSettingsRequest) {
      return _i22.UpdateFinanceSettingsRequest.fromJson(data) as T;
    }
    if (t == _i23.UserBadge) {
      return _i23.UserBadge.fromJson(data) as T;
    }
    if (t == _i1.getType<_i5.AnalyticsSummary?>()) {
      return (data != null ? _i5.AnalyticsSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.CreateFinanceTransactionRequest?>()) {
      return (data != null
              ? _i6.CreateFinanceTransactionRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i7.ExportCsvPayload?>()) {
      return (data != null ? _i7.ExportCsvPayload.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.FinanceSettingsDto?>()) {
      return (data != null ? _i8.FinanceSettingsDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.FinanceSnapshot?>()) {
      return (data != null ? _i9.FinanceSnapshot.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.FinanceTransactionDto?>()) {
      return (data != null ? _i10.FinanceTransactionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i11.GamificationProfile?>()) {
      return (data != null ? _i11.GamificationProfile.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i12.Greeting?>()) {
      return (data != null ? _i12.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.ImportLocalSnapshotRequest?>()) {
      return (data != null
              ? _i13.ImportLocalSnapshotRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i14.ImportLocalSnapshotResult?>()) {
      return (data != null
              ? _i14.ImportLocalSnapshotResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i15.ImportRecurringRequest?>()) {
      return (data != null ? _i15.ImportRecurringRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i16.ImportSettingsRequest?>()) {
      return (data != null ? _i16.ImportSettingsRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i17.ImportTransactionRequest?>()) {
      return (data != null
              ? _i17.ImportTransactionRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i18.NightlyScoringPayload?>()) {
      return (data != null ? _i18.NightlyScoringPayload.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i19.ReceiptUploadTicket?>()) {
      return (data != null ? _i19.ReceiptUploadTicket.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i20.RecurringPaymentDto?>()) {
      return (data != null ? _i20.RecurringPaymentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i21.RecurringPaymentRequest?>()) {
      return (data != null ? _i21.RecurringPaymentRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i22.UpdateFinanceSettingsRequest?>()) {
      return (data != null
              ? _i22.UpdateFinanceSettingsRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i23.UserBadge?>()) {
      return (data != null ? _i23.UserBadge.fromJson(data) : null) as T;
    }
    if (t == Map<String, double>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<double>(v)),
          )
          as T;
    }
    if (t == List<_i10.FinanceTransactionDto>) {
      return (data as List)
              .map((e) => deserialize<_i10.FinanceTransactionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i20.RecurringPaymentDto>) {
      return (data as List)
              .map((e) => deserialize<_i20.RecurringPaymentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i17.ImportTransactionRequest>) {
      return (data as List)
              .map((e) => deserialize<_i17.ImportTransactionRequest>(e))
              .toList()
          as T;
    }
    if (t == List<_i15.ImportRecurringRequest>) {
      return (data as List)
              .map((e) => deserialize<_i15.ImportRecurringRequest>(e))
              .toList()
          as T;
    }
    if (t == Map<String, double>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<double>(v)),
          )
          as T;
    }
    if (t == List<_i24.UserBadge>) {
      return (data as List).map((e) => deserialize<_i24.UserBadge>(e)).toList()
          as T;
    }
    try {
      return _i3.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i4.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i2.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i5.AnalyticsSummary => 'AnalyticsSummary',
      _i6.CreateFinanceTransactionRequest => 'CreateFinanceTransactionRequest',
      _i7.ExportCsvPayload => 'ExportCsvPayload',
      _i8.FinanceSettingsDto => 'FinanceSettingsDto',
      _i9.FinanceSnapshot => 'FinanceSnapshot',
      _i10.FinanceTransactionDto => 'FinanceTransactionDto',
      _i11.GamificationProfile => 'GamificationProfile',
      _i12.Greeting => 'Greeting',
      _i13.ImportLocalSnapshotRequest => 'ImportLocalSnapshotRequest',
      _i14.ImportLocalSnapshotResult => 'ImportLocalSnapshotResult',
      _i15.ImportRecurringRequest => 'ImportRecurringRequest',
      _i16.ImportSettingsRequest => 'ImportSettingsRequest',
      _i17.ImportTransactionRequest => 'ImportTransactionRequest',
      _i18.NightlyScoringPayload => 'NightlyScoringPayload',
      _i19.ReceiptUploadTicket => 'ReceiptUploadTicket',
      _i20.RecurringPaymentDto => 'RecurringPaymentDto',
      _i21.RecurringPaymentRequest => 'RecurringPaymentRequest',
      _i22.UpdateFinanceSettingsRequest => 'UpdateFinanceSettingsRequest',
      _i23.UserBadge => 'UserBadge',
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
      case _i5.AnalyticsSummary():
        return 'AnalyticsSummary';
      case _i6.CreateFinanceTransactionRequest():
        return 'CreateFinanceTransactionRequest';
      case _i7.ExportCsvPayload():
        return 'ExportCsvPayload';
      case _i8.FinanceSettingsDto():
        return 'FinanceSettingsDto';
      case _i9.FinanceSnapshot():
        return 'FinanceSnapshot';
      case _i10.FinanceTransactionDto():
        return 'FinanceTransactionDto';
      case _i11.GamificationProfile():
        return 'GamificationProfile';
      case _i12.Greeting():
        return 'Greeting';
      case _i13.ImportLocalSnapshotRequest():
        return 'ImportLocalSnapshotRequest';
      case _i14.ImportLocalSnapshotResult():
        return 'ImportLocalSnapshotResult';
      case _i15.ImportRecurringRequest():
        return 'ImportRecurringRequest';
      case _i16.ImportSettingsRequest():
        return 'ImportSettingsRequest';
      case _i17.ImportTransactionRequest():
        return 'ImportTransactionRequest';
      case _i18.NightlyScoringPayload():
        return 'NightlyScoringPayload';
      case _i19.ReceiptUploadTicket():
        return 'ReceiptUploadTicket';
      case _i20.RecurringPaymentDto():
        return 'RecurringPaymentDto';
      case _i21.RecurringPaymentRequest():
        return 'RecurringPaymentRequest';
      case _i22.UpdateFinanceSettingsRequest():
        return 'UpdateFinanceSettingsRequest';
      case _i23.UserBadge():
        return 'UserBadge';
    }
    className = _i2.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod.$className';
    }
    className = _i3.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i4.Protocol().getClassNameForObject(data);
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
      return deserialize<_i5.AnalyticsSummary>(data['data']);
    }
    if (dataClassName == 'CreateFinanceTransactionRequest') {
      return deserialize<_i6.CreateFinanceTransactionRequest>(data['data']);
    }
    if (dataClassName == 'ExportCsvPayload') {
      return deserialize<_i7.ExportCsvPayload>(data['data']);
    }
    if (dataClassName == 'FinanceSettingsDto') {
      return deserialize<_i8.FinanceSettingsDto>(data['data']);
    }
    if (dataClassName == 'FinanceSnapshot') {
      return deserialize<_i9.FinanceSnapshot>(data['data']);
    }
    if (dataClassName == 'FinanceTransactionDto') {
      return deserialize<_i10.FinanceTransactionDto>(data['data']);
    }
    if (dataClassName == 'GamificationProfile') {
      return deserialize<_i11.GamificationProfile>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i12.Greeting>(data['data']);
    }
    if (dataClassName == 'ImportLocalSnapshotRequest') {
      return deserialize<_i13.ImportLocalSnapshotRequest>(data['data']);
    }
    if (dataClassName == 'ImportLocalSnapshotResult') {
      return deserialize<_i14.ImportLocalSnapshotResult>(data['data']);
    }
    if (dataClassName == 'ImportRecurringRequest') {
      return deserialize<_i15.ImportRecurringRequest>(data['data']);
    }
    if (dataClassName == 'ImportSettingsRequest') {
      return deserialize<_i16.ImportSettingsRequest>(data['data']);
    }
    if (dataClassName == 'ImportTransactionRequest') {
      return deserialize<_i17.ImportTransactionRequest>(data['data']);
    }
    if (dataClassName == 'NightlyScoringPayload') {
      return deserialize<_i18.NightlyScoringPayload>(data['data']);
    }
    if (dataClassName == 'ReceiptUploadTicket') {
      return deserialize<_i19.ReceiptUploadTicket>(data['data']);
    }
    if (dataClassName == 'RecurringPaymentDto') {
      return deserialize<_i20.RecurringPaymentDto>(data['data']);
    }
    if (dataClassName == 'RecurringPaymentRequest') {
      return deserialize<_i21.RecurringPaymentRequest>(data['data']);
    }
    if (dataClassName == 'UpdateFinanceSettingsRequest') {
      return deserialize<_i22.UpdateFinanceSettingsRequest>(data['data']);
    }
    if (dataClassName == 'UserBadge') {
      return deserialize<_i23.UserBadge>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _i2.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i3.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i4.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  @override
  _i1.Table? getTableForType(Type t) {
    {
      var table = _i3.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i4.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i2.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i11.GamificationProfile:
        return _i11.GamificationProfile.t;
      case _i23.UserBadge:
        return _i23.UserBadge.t;
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'smart_finance';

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
      return _i3.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i4.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
