import 'package:smart_finance_server/src/finance/receipt_policy.dart';
import 'package:test/test.dart';
import 'dart:typed_data';

void main() {
  test('builds a private deterministic path for supported receipt types', () {
    expect(
      receiptPath(
        userId: '550e8400-e29b-41d4-a716-446655440000',
        transactionClientId: '../salary july',
        mimeType: 'image/png',
        contentLength: 1024,
      ),
      startsWith(
        'receipts/550e8400-e29b-41d4-a716-446655440000/',
      ),
    );
    expect(
      receiptPath(
        userId: '550e8400-e29b-41d4-a716-446655440000',
        transactionClientId: '../salary july',
        mimeType: 'image/png',
        contentLength: 1024,
      ),
      endsWith('.png'),
    );
    expect(
      receiptPath(
        userId: '550e8400-e29b-41d4-a716-446655440000',
        transactionClientId: '../salary july',
        mimeType: 'image/png',
        contentLength: 1024,
      ),
      isNot(contains('..')),
    );
  });

  test('rejects unsupported types and files larger than 5 MB', () {
    expect(
      () => receiptPath(
        userId: 'user',
        transactionClientId: 'transaction',
        mimeType: 'application/pdf',
        contentLength: 100,
      ),
      throwsArgumentError,
    );
    expect(
      () => receiptPath(
        userId: 'user',
        transactionClientId: 'transaction',
        mimeType: 'image/jpeg',
        contentLength: maxReceiptBytes + 1,
      ),
      throwsArgumentError,
    );
  });

  test('checks that uploaded bytes match the receipt extension', () {
    expect(
      receiptBytesMatchPath(
        Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]).buffer.asByteData(),
        'receipts/user/client.jpg',
      ),
      isTrue,
    );
    expect(
      receiptBytesMatchPath(
        Uint8List.fromList([
          0x25,
          0x50,
          0x44,
          0x46,
        ]).buffer.asByteData(),
        'receipts/user/client.png',
      ),
      isFalse,
    );
  });
}
