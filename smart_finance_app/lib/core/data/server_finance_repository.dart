import 'dart:io';
import 'dart:typed_data';

import 'package:smart_finance_client/smart_finance_client.dart';

import 'finance_repository.dart';

class ServerFinanceRepository implements FinanceRepository {
  ServerFinanceRepository(this.client);

  final Client client;

  @override
  Future<FinanceSnapshot> getSnapshot() => client.finance.getSnapshot();

  @override
  Future<ImportLocalSnapshotResult> importLocalSnapshot(
    ImportLocalSnapshotRequest request,
  ) =>
      client.finance.importLocalSnapshot(request);

  @override
  Future<FinanceSnapshot> createTransaction(
    CreateFinanceTransactionRequest request,
  ) => client.finance.createTransaction(request);

  @override
  Future<FinanceSnapshot> deleteTransaction(String clientId) =>
      client.finance.deleteTransaction(clientId);

  @override
  Future<FinanceSnapshot> updateSettings(
    UpdateFinanceSettingsRequest request,
  ) => client.finance.updateSettings(request);

  @override
  Future<FinanceSnapshot> createRecurring(RecurringPaymentRequest request) =>
      client.finance.createRecurring(request);

  @override
  Future<FinanceSnapshot> updateRecurring(RecurringPaymentRequest request) =>
      client.finance.updateRecurring(request);

  @override
  Future<FinanceSnapshot> toggleRecurring(String clientId, bool enabled) =>
      client.finance.toggleRecurring(clientId, enabled);

  @override
  Future<FinanceSnapshot> deleteRecurring(String clientId) =>
      client.finance.deleteRecurring(clientId);

  @override
  Future<FinanceSnapshot> uploadReceipt(
    String transactionClientId,
    File file,
  ) async {
    final length = await file.length();
    final ticket = await client.receipt.createUploadTicket(
      transactionClientId,
      _mimeType(file.path),
      length,
    );
    final uploaded = await FileUploader(
      ticket.uploadDescription,
    ).upload(file.openRead(), length);
    if (!uploaded ||
        !await client.receipt.verifyUpload(transactionClientId, ticket.path)) {
      throw StateError('Receipt upload failed');
    }
    return getSnapshot();
  }

  @override
  Future<ByteData> downloadReceipt(String transactionClientId) =>
      client.receipt.downloadReceipt(transactionClientId);
}

String _mimeType(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  throw ArgumentError.value(path, 'file', 'Unsupported receipt type');
}
