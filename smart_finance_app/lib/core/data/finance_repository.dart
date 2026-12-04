import 'dart:io';
import 'dart:typed_data';

import 'package:smart_finance_client/smart_finance_client.dart';

abstract interface class FinanceRepository {
  Future<FinanceSnapshot> getSnapshot();

  Future<ImportLocalSnapshotResult> importLocalSnapshot(
    ImportLocalSnapshotRequest request,
  );

  Future<FinanceSnapshot> createTransaction(
    CreateFinanceTransactionRequest request,
  );

  Future<FinanceSnapshot> deleteTransaction(String clientId);

  Future<FinanceSnapshot> updateSettings(UpdateFinanceSettingsRequest request);

  Future<FinanceSnapshot> createRecurring(RecurringPaymentRequest request);

  Future<FinanceSnapshot> updateRecurring(RecurringPaymentRequest request);

  Future<FinanceSnapshot> toggleRecurring(String clientId, bool enabled);

  Future<FinanceSnapshot> deleteRecurring(String clientId);

  Future<FinanceSnapshot> uploadReceipt(String transactionClientId, File file);

  Future<ByteData> downloadReceipt(String transactionClientId);
}
