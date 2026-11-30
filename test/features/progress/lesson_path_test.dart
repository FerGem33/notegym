import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/now_provider.dart';
import 'package:flutter_test/flutter_test.dart';

List<LessonStatus> statuses(LessonPath path) => [
  for (final unit in UnitId.values) path.status(unit),
];

const _locked = LessonStatus.locked;
const _current = LessonStatus.current;
const _done = LessonStatus.completed;
const _open = LessonStatus.open;

void main() {
  test('a new account has only the first unit', () {
    expect(statuses(const LessonPath({})), [
      _current,
      _locked,
      _locked,
      _locked,
      _locked,
    ]);
  });

  test('the next unit opens with the third passing round, not before', () {
    for (final rounds in [0, 1, 2]) {
      final path = LessonPath({UnitId.treble: rounds});
      expect(path.isUnlocked(UnitId.bass), isFalse, reason: '$rounds');
    }
    expect(statuses(const LessonPath({UnitId.treble: 3})), [
      _done,
      _current,
      _locked,
      _locked,
      _locked,
    ]);
  });

  test('each completed unit opens only the one after it', () {
    for (var i = 0; i < UnitId.values.length; i++) {
      final path = LessonPath({
        for (final unit in UnitId.values.take(i)) unit: 3,
      });
      expect(path.status(UnitId.values[i]), _current);
      expect(UnitId.values.skip(i + 1).map(path.status), everyElement(_locked));
    }
  });

  test('a finished path has no current unit', () {
    final path = LessonPath({for (final unit in UnitId.values) unit: 3});
    expect(statuses(path), everyElement(_done));
  });

  test('progress earned before there were locks stays open', () {
    const path = LessonPath({UnitId.intervals: 1});
    expect(statuses(path), [_current, _locked, _locked, _open, _locked]);
    // It doesn't open what comes after.
    expect(path.isUnlocked(UnitId.chords), isFalse);
  });

  test('unlocking everything for testing changes no progress', () {
    const path = LessonPath({}, unlockAll: true);
    expect(statuses(path), [_current, _open, _open, _open, _open]);
    expect(path.rounds(UnitId.chords), 0);
  });

  group('time until the day changes', () {
    test('stops at local midnight', () {
      final now = DateTime(2026, 11, 28, 23, 59, 30);
      expect(untilNextDay(now), lessThanOrEqualTo(const Duration(seconds: 30)));
      expect(untilNextDay(now), greaterThan(Duration.zero));
    });

    test('also stops at UTC midnight, when the week can change', () {
      final now = DateTime.utc(2026, 11, 29, 23, 59);
      expect(untilNextDay(now), lessThanOrEqualTo(const Duration(minutes: 1)));
    });

    test('is never zero or more than a day', () {
      for (var hour = 0; hour < 48; hour++) {
        final wait = untilNextDay(DateTime(2026, 11, 28, hour));
        expect(wait, greaterThan(Duration.zero), reason: '$hour');
        expect(wait, lessThanOrEqualTo(const Duration(hours: 25)));
      }
    });
  });
}
