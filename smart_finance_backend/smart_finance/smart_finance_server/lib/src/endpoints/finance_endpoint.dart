import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../finance/finance_service.dart';
import '../generated/protocol.dart';

class FinanceEndpoint extends Endpoint {
  FinanceEndpoint({FinanceService? service})
    : _service = service ?? FinanceService();

  final FinanceService _service;

  @override
  bool get requireLogin => true;

  Future<FinanceSnapshot> getSnapshot(Session session) {
    return _service.getSnapshot(
      session,
      session.authenticated!.authUserId,
    );
  }

  Future<FinanceSnapshot> createTransaction(
    Session session,
    CreateFinanceTransactionRequest request,
  ) {
    return _service.createTransaction(
      session,
      session.authenticated!.authUserId,
      request,
    );
  }

  Future<FinanceSnapshot> deleteTransaction(
    Session session,
    String clientId,
  ) {
    return _service.deleteTransaction(
      session,
      session.authenticated!.authUserId,
      clientId,
    );
  }

  Future<FinanceSnapshot> updateSettings(
    Session session,
    UpdateFinanceSettingsRequest request,
  ) {
    return _service.updateSettings(
      session,
      session.authenticated!.authUserId,
      request,
    );
  }

  Future<FinanceSnapshot> createRecurring(
    Session session,
    RecurringPaymentRequest request,
  ) {
    return _service.createRecurring(
      session,
      session.authenticated!.authUserId,
      request,
    );
  }

  Future<FinanceSnapshot> updateRecurring(
    Session session,
    RecurringPaymentRequest request,
  ) {
    return _service.updateRecurring(
      session,
      session.authenticated!.authUserId,
      request,
    );
  }

  Future<FinanceSnapshot> toggleRecurring(
    Session session,
    String clientId,
    bool enabled,
  ) {
    return _service.toggleRecurring(
      session,
      session.authenticated!.authUserId,
      clientId,
      enabled,
    );
  }

  Future<FinanceSnapshot> deleteRecurring(
    Session session,
    String clientId,
  ) {
    return _service.deleteRecurring(
      session,
      session.authenticated!.authUserId,
      clientId,
    );
  }

  Future<ImportLocalSnapshotResult> importLocalSnapshot(
    Session session,
    ImportLocalSnapshotRequest request,
  ) {
    return _service.importLocalSnapshot(
      session,
      session.authenticated!.authUserId,
      request,
    );
  }
}
