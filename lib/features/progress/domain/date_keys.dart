/// Text keys for days and weeks, as stored in Firestore.
library;

String _two(int value) => value.toString().padLeft(2, '0');

/// `YYYY-MM-DD` for the calendar day of [date], in its own time zone. Pass
/// local time for streaks and daily values.
String dateKey(DateTime date) =>
    '${date.year}-${_two(date.month)}-${_two(date.day)}';

/// The ISO 8601 week of [instant] in UTC, such as `2026-W48`. Weeks start on
/// Monday, and the first week of a year is the one with its first Thursday.
String weekId(DateTime instant) {
  final utc = instant.toUtc();
  // The week belongs to the year of its Thursday. UTC avoids clock changes.
  final thursday = DateTime.utc(
    utc.year,
    utc.month,
    utc.day + DateTime.thursday - utc.weekday,
  );
  final dayOfYear = thursday.difference(DateTime.utc(thursday.year)).inDays;
  return '${thursday.year}-W${_two(dayOfYear ~/ 7 + 1)}';
}
