import 'package:smart_finance_server/src/finance/recurring_schedule.dart';
import 'package:test/test.dart';

void main() {
  test('uses the last day when a recurring day is missing from a month', () {
    expect(scheduledLocalDate(2025, 2, 31), DateTime(2025, 2, 28));
    expect(scheduledLocalDate(2024, 2, 31), DateTime(2024, 2, 29));
    expect(scheduledLocalDate(2026, 4, 31), DateTime(2026, 4, 30));
    expect(scheduledLocalDate(2026, 7, 31), DateTime(2026, 7, 31));
  });

  test('rejects schedule days outside 1 to 31', () {
    expect(() => scheduledLocalDate(2026, 7, 0), throwsArgumentError);
    expect(() => scheduledLocalDate(2026, 7, 32), throwsArgumentError);
  });
}
