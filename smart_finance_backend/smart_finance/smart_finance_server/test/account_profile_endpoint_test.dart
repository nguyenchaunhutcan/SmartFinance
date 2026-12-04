import 'package:smart_finance_server/src/endpoints/account_profile_endpoint.dart';
import 'package:test/test.dart';

void main() {
  group('normalizeAccountFullName', () {
    test('trims and collapses whitespace', () {
      expect(
        normalizeAccountFullName('  Nguyễn   Văn\n An  '),
        'Nguyễn Văn An',
      );
    });

    test('accepts the inclusive length limits', () {
      expect(normalizeAccountFullName('An'), 'An');
      expect(normalizeAccountFullName('a' * 80), 'a' * 80);
    });

    test('rejects null, blank, short, and long names', () {
      for (final invalidName in <String?>[null, '', ' ', 'A', 'a' * 81]) {
        expect(
          () => normalizeAccountFullName(invalidName),
          throwsArgumentError,
          reason: 'Expected "$invalidName" to be rejected.',
        );
      }
    });

    test('counts Unicode code points instead of UTF-16 code units', () {
      expect(normalizeAccountFullName('😀A'), '😀A');
      expect(
        () => normalizeAccountFullName('😀'),
        throwsArgumentError,
      );
    });
  });
}
