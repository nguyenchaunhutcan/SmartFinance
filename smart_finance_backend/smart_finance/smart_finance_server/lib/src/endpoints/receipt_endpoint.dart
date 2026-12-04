import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../finance/finance_sql_repository.dart';
import '../finance/receipt_policy.dart';
import '../generated/protocol.dart';

class ReceiptEndpoint extends Endpoint {
  ReceiptEndpoint({FinanceSqlRepository? repository})
    : _repository = repository ?? FinanceSqlRepository();

  static const _storageId = 'private';

  final FinanceSqlRepository _repository;

  @override
  bool get requireLogin => true;

  Future<ReceiptUploadTicket> createUploadTicket(
    Session session,
    String transactionClientId,
    String mimeType,
    int contentLength,
  ) async {
    final userId = session.authenticated!.authUserId;
    await _requireOwnedTransaction(session, userId, transactionClientId);
    final path = receiptPath(
      userId: userId.uuid,
      transactionClientId: transactionClientId,
      mimeType: mimeType,
      contentLength: contentLength,
    );
    await session.db.unsafeExecute(
      '''
DELETE FROM serverpod_cloud_storage_direct_upload
WHERE "storageId" = @storageId AND path = @path
''',
      parameters: QueryParameters.named({
        'storageId': _storageId,
        'path': path,
      }),
    );
    final description = await session.storage.createDirectFileUploadDescription(
      storageId: _storageId,
      path: path,
      maxFileSize: maxReceiptBytes,
      contentLength: contentLength,
      preventOverwrite: true,
    );
    if (description == null) {
      throw StateError('Could not create receipt upload ticket');
    }
    return ReceiptUploadTicket(uploadDescription: description, path: path);
  }

  Future<bool> verifyUpload(
    Session session,
    String transactionClientId,
    String path,
  ) async {
    final userId = session.authenticated!.authUserId;
    await _requireOwnedTransaction(session, userId, transactionClientId);
    if (!receiptPathBelongsTo(
      path: path,
      userId: userId.uuid,
      transactionClientId: transactionClientId,
    )) {
      throw ArgumentError.value(path, 'path', 'Invalid receipt path');
    }
    if (!await session.storage.verifyDirectFileUpload(
      storageId: _storageId,
      path: path,
    )) {
      return false;
    }
    final bytes = await session.storage.retrieveFile(
      storageId: _storageId,
      path: path,
    );
    if (bytes == null ||
        bytes.lengthInBytes == 0 ||
        bytes.lengthInBytes > maxReceiptBytes ||
        !receiptBytesMatchPath(bytes, path)) {
      await session.storage.deleteFile(storageId: _storageId, path: path);
      return false;
    }
    await _repository.attachReceipt(
      session,
      userId,
      transactionClientId,
      path,
    );
    return true;
  }

  Future<ByteData> downloadReceipt(
    Session session,
    String transactionClientId,
  ) async {
    final userId = session.authenticated!.authUserId;
    final path = await _repository.getReceiptPath(
      session,
      userId,
      transactionClientId,
    );
    if (path == null ||
        !receiptPathBelongsTo(
          path: path,
          userId: userId.uuid,
          transactionClientId: transactionClientId,
        )) {
      throw StateError('Receipt not found');
    }
    final bytes = await session.storage.retrieveFile(
      storageId: _storageId,
      path: path,
    );
    if (bytes == null) throw StateError('Receipt not found');
    return bytes;
  }

  Future<void> _requireOwnedTransaction(
    Session session,
    UuidValue userId,
    String transactionClientId,
  ) async {
    if (!await _repository.transactionExists(
      session,
      userId,
      transactionClientId,
    )) {
      throw StateError('Transaction not found');
    }
  }
}
