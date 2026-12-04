import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'finance_money.dart';
import 'finance_sql_repository.dart';

class FinanceService {
  FinanceService({FinanceSqlRepository? repository})
    : _repository = repository ?? FinanceSqlRepository();

  final FinanceSqlRepository _repository;

  Future<FinanceSnapshot> getSnapshot(
    Session session,
    UuidValue userId,
  ) {
    return _repository.getSnapshot(session, userId);
  }

  Future<FinanceSnapshot> createTransaction(
    Session session,
    UuidValue userId,
    CreateFinanceTransactionRequest request,
  ) async {
    _requireText(request.clientId, 'clientId');
    _requireText(request.category, 'category');
    if (request.type != 'INCOME' && request.type != 'EXPENSE') {
      throw ArgumentError.value(request.type, 'type');
    }
    validateVndAmount(request.amount);
    validateVndAmount(request.roundUp, fieldName: 'roundUp');
    if (request.type == 'INCOME' && request.roundUp != 0) {
      throw ArgumentError.value(request.roundUp, 'roundUp');
    }
    final now = DateTime.now().toUtc();
    await _repository.createTransaction(
      session,
      userId,
      request,
      _resolveOccurredAt(request.occurredAt, now),
      now,
    );
    return getSnapshot(session, userId);
  }

  /// Backdating is allowed so that users can record past spending, but a
  /// transaction may never be dated in the future.
  static DateTime _resolveOccurredAt(DateTime? requested, DateTime now) {
    if (requested == null) return now;
    final occurredAt = requested.toUtc();
    if (occurredAt.isAfter(now)) {
      throw ArgumentError.value(requested, 'occurredAt');
    }
    return occurredAt;
  }

  Future<FinanceSnapshot> deleteTransaction(
    Session session,
    UuidValue userId,
    String clientId,
  ) async {
    _requireText(clientId, 'clientId');
    await _repository.deleteTransaction(session, userId, clientId);
    return getSnapshot(session, userId);
  }

  Future<FinanceSnapshot> updateSettings(
    Session session,
    UuidValue userId,
    UpdateFinanceSettingsRequest request,
  ) async {
    if (!request.budgetAlertThreshold.isFinite ||
        request.budgetAlertThreshold < .7 ||
        request.budgetAlertThreshold > 1) {
      throw ArgumentError.value(
        request.budgetAlertThreshold,
        'budgetAlertThreshold',
      );
    }
    _requireText(request.timezone, 'timezone');
    await _repository.updateSettings(session, userId, request);
    return getSnapshot(session, userId);
  }

  Future<FinanceSnapshot> createRecurring(
    Session session,
    UuidValue userId,
    RecurringPaymentRequest request,
  ) async {
    _validateRecurring(request);
    await _repository.createRecurring(session, userId, request);
    return getSnapshot(session, userId);
  }

  Future<FinanceSnapshot> updateRecurring(
    Session session,
    UuidValue userId,
    RecurringPaymentRequest request,
  ) async {
    _validateRecurring(request);
    await _repository.updateRecurring(session, userId, request);
    return getSnapshot(session, userId);
  }

  Future<FinanceSnapshot> toggleRecurring(
    Session session,
    UuidValue userId,
    String clientId,
    bool enabled,
  ) async {
    _requireText(clientId, 'clientId');
    await _repository.toggleRecurring(session, userId, clientId, enabled);
    return getSnapshot(session, userId);
  }

  Future<FinanceSnapshot> deleteRecurring(
    Session session,
    UuidValue userId,
    String clientId,
  ) async {
    _requireText(clientId, 'clientId');
    await _repository.deleteRecurring(session, userId, clientId);
    return getSnapshot(session, userId);
  }

  Future<ImportLocalSnapshotResult> importLocalSnapshot(
    Session session,
    UuidValue userId,
    ImportLocalSnapshotRequest request,
  ) async {
    if (request.sourceHash.trim().isEmpty) {
      throw ArgumentError.value(request.sourceHash, 'sourceHash');
    }
    final result = await _repository.importLocalSnapshot(
      session,
      userId,
      request,
    );
    final snapshot = await getSnapshot(session, userId);
    return ImportLocalSnapshotResult(
      snapshot: snapshot,
      imported: result.imported,
      skippedReceiptCount: result.skippedReceipts,
    );
  }

  void _validateRecurring(RecurringPaymentRequest request) {
    _requireText(request.clientId, 'clientId');
    _requireText(request.name, 'name');
    _requireText(request.category, 'category');
    validateVndAmount(request.amount);
    if (request.day < 1 || request.day > 31) {
      throw ArgumentError.value(request.day, 'day');
    }
  }

  void _requireText(String value, String fieldName) {
    if (value.trim().isEmpty) throw ArgumentError.value(value, fieldName);
  }
}
