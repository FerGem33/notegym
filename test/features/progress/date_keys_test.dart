import 'package:final_proyect/features/progress/domain/date_keys.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dateKey pads and uses the given calendar day', () {
    expect(dateKey(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
    expect(dateKey(DateTime(2026, 12, 31)), '2026-12-31');
  });

  test('weekId follows ISO 8601', () {
    final cases = {
      DateTime.utc(2026, 11, 28): '2026-W48',
      // Weeks start on Monday.
      DateTime.utc(2026, 11, 29, 23, 59, 59): '2026-W48',
      DateTime.utc(2026, 11, 30): '2026-W49',
      DateTime.utc(2026, 1, 1): '2026-W01',
      // Late December can belong to the next year.
      DateTime.utc(2024, 12, 30): '2025-W01',
      // Early January can belong to the previous year, with 53 weeks.
      DateTime.utc(2027, 1, 3): '2026-W53',
      DateTime.utc(2027, 1, 4): '2027-W01',
      DateTime.utc(2021, 1, 1): '2020-W53',
      DateTime.utc(2024, 2, 29): '2024-W09',
    };
    cases.forEach((date, expected) {
      expect(weekId(date), expected, reason: '$date');
    });
  });

  test('weekId uses UTC whatever the input time zone', () {
    final instant = DateTime.utc(2026, 11, 30, 1);
    expect(weekId(instant.toLocal()), '2026-W49');
  });
}
