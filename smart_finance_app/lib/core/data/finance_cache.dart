import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:smart_finance_client/smart_finance_client.dart';

class FinanceCache {
  factory FinanceCache({
    String userKey = 'default',
    Future<File> Function()? fileProvider,
  }) => FinanceCache._(userKey, fileProvider);

  FinanceCache._(this.userKey, this._fileProvider);

  factory FinanceCache.forTesting({
    required Future<File> Function() fileProvider,
  }) => FinanceCache(userKey: 'test', fileProvider: fileProvider);

  final String userKey;
  final Future<File> Function()? _fileProvider;

  Future<File> get file async {
    if (_fileProvider != null) return _fileProvider();
    final directory = await getApplicationDocumentsDirectory();
    final safeKey = userKey.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File(
      '${directory.path}${Platform.pathSeparator}'
      'smart_finance_${safeKey}_cache_v2.json',
    );
  }

  Future<FinanceSnapshot?> loadSnapshot() async {
    final target = await file;
    if (!await target.exists()) return null;
    final json = jsonDecode(await target.readAsString());
    if (json is! Map<String, dynamic> || json['schemaVersion'] != 2) {
      return null;
    }
    final snapshot = json['snapshot'];
    if (snapshot is! Map) return null;
    return FinanceSnapshot.fromJson(Map<String, dynamic>.from(snapshot));
  }

  Future<void> saveSnapshot(FinanceSnapshot snapshot) async {
    final target = await file;
    await target.writeAsString(
      jsonEncode({'schemaVersion': 2, 'snapshot': snapshot.toJson()}),
      flush: true,
    );
  }

  /// Copies [legacyFile] byte-for-byte to a `.legacy.json` sibling.
  ///
  /// Call this **before** sending the import request so the backup exists even
  /// if the import fails. Does nothing if [legacyFile] does not exist.
  Future<File?> saveLegacyBackup(File legacyFile) async {
    if (!await legacyFile.exists()) return null;
    final backupPath = legacyFile.path.replaceFirst(
      RegExp(r'\.json$'),
      '.legacy.json',
    );
    return legacyFile.copy(backupPath);
  }

  Future<File?> cachedReceipt(String transactionClientId) async {
    final target = await _receiptFile(transactionClientId);
    return await target.exists() ? target : null;
  }

  Future<File> cacheReceipt(String transactionClientId, ByteData bytes) async {
    final target = await _receiptFile(transactionClientId);
    await target.writeAsBytes(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      flush: true,
    );
    return target;
  }

  Future<File> _receiptFile(String transactionClientId) async {
    final snapshotFile = await file;
    final safeId = transactionClientId.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );
    return File(
      '${snapshotFile.parent.path}${Platform.pathSeparator}'
      'receipt_$safeId.bin',
    );
  }
}
