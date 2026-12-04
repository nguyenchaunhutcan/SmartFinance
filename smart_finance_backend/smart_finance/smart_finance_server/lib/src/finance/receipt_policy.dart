import 'dart:convert';
import 'dart:typed_data';

const maxReceiptBytes = 5 * 1024 * 1024;

const _receiptExtensions = <String, String>{
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
};

bool receiptPathBelongsTo({
  required String path,
  required String userId,
  required String transactionClientId,
}) {
  return _receiptExtensions.keys.any(
    (mimeType) =>
        path ==
        receiptPath(
          userId: userId,
          transactionClientId: transactionClientId,
          mimeType: mimeType,
          contentLength: 1,
        ),
  );
}

String receiptPath({
  required String userId,
  required String transactionClientId,
  required String mimeType,
  required int contentLength,
}) {
  final extension = _receiptExtensions[mimeType.toLowerCase()];
  if (extension == null) {
    throw ArgumentError.value(mimeType, 'mimeType', 'Unsupported receipt type');
  }
  if (contentLength <= 0 || contentLength > maxReceiptBytes) {
    throw ArgumentError.value(
      contentLength,
      'contentLength',
      'Receipt must be between 1 byte and 5 MB',
    );
  }
  if (userId.trim().isEmpty || transactionClientId.trim().isEmpty) {
    throw ArgumentError('User and transaction IDs must not be empty');
  }

  final safeClientId = base64Url
      .encode(utf8.encode(transactionClientId))
      .replaceAll('=', '');
  return 'receipts/$userId/$safeClientId.$extension';
}

bool receiptBytesMatchPath(ByteData bytes, String path) {
  final values = bytes.buffer.asUint8List(
    bytes.offsetInBytes,
    bytes.lengthInBytes,
  );

  final isJpg = values.length >= 3 &&
      values[0] == 0xFF &&
      values[1] == 0xD8 &&
      values[2] == 0xFF;

  const pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  final isPng = values.length >= pngSignature.length && _startsWith(values, pngSignature);

  final isWebp = values.length >= 12 &&
      _startsWith(values, const [0x52, 0x49, 0x46, 0x46]) &&
      values[8] == 0x57 &&
      values[9] == 0x45 &&
      values[10] == 0x42 &&
      values[11] == 0x50;

  return isJpg || isPng || isWebp;
}

bool _startsWith(Uint8List values, List<int> signature) {
  for (var index = 0; index < signature.length; index++) {
    if (values[index] != signature[index]) return false;
  }
  return true;
}
