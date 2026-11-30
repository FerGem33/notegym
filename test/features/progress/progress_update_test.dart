import 'dart:convert';
import 'dart:io';

import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/data/round_writes.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/progress_status.dart';
import 'package:final_proyect/features/progress/domain/progress_update.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scoring_test.dart' show roundOf;

UserProfile user({
  int streak = 0,
  String? lastPractice,
  String? dailyDate,
  int dailyXp = 0,
  Map<UnitId, int> units = const {},
}) => UserProfile(
  displayName: 'Ana',
  language: 'en',
  streakCount: streak,
  lastPracticeDate: lastPractice,
  dailyDate: dailyDate,
  dailyXp: dailyXp,
  unitProgress: units,
);

PublicProfile publicIn(String week, [int xp = 0]) => PublicProfile(
  displayName: 'Ana',
  friendCode: 'ABCD2345',
  weekId: week,
  weeklyXp: xp,
);

ProgressUpdate plan({
  UserProfile? profile,
  PublicProfile? publicProfile,
  CompletedRound? round,
  DateTime? now,
}) => planProgress(
  user: profile ?? user(),
  publicProfile: publicProfile ?? publicIn('2026-W48'),
  round: round ?? roundOf(10, 0),
  now: now ?? DateTime(2026, 11, 28, 12),
);

class _TestValues implements ServerValues {
  @override
  Object increment(int amount) => {r'$increment': amount};

  @override
  Object serverTimestamp() => r'$serverTimestamp';
}

void main() {
  group('streak', () {
    for (final (name, last, before, after) in [
      ('starts at 1', null, 0, 1),
      ('stays on the same day', '2026-11-28', 4, 4),
      ('grows the next day', '2026-11-27', 4, 5),
      ('restarts after a missed day', '2026-11-26', 4, 1),
      ('restarts after a long break', '2026-01-01', 30, 1),
      ('restarts if the phone date went backwards', '2026-11-30', 4, 1),
    ]) {
      test(name, () {
        final update = plan(
          profile: user(streak: before, lastPractice: last),
        );
        expect(update.streakCount, after);
        expect(update.today, '2026-11-28');
      });
    }

    test('continues across months, years and leap days', () {
      for (final (last, now) in [
        ('2026-11-30', DateTime(2026, 12, 1)),
        ('2026-12-31', DateTime(2027, 1, 1)),
        ('2028-02-29', DateTime(2028, 3, 1)),
        // Just after midnight.
        ('2026-11-27', DateTime(2026, 11, 28, 0, 0, 1)),
      ]) {
        final update = plan(
          profile: user(streak: 2, lastPractice: last),
          now: now,
        );
        expect(update.streakCount, 3, reason: '$last -> $now');
      }
    });

    test('shows as 0 once a day has been missed', () {
      final profile = user(streak: 6, lastPractice: '2026-11-27');
      expect(currentStreak(profile, DateTime(2026, 11, 27, 23)), 6);
      expect(currentStreak(profile, DateTime(2026, 11, 28, 23)), 6);
      expect(currentStreak(profile, DateTime(2026, 11, 29)), 0);
      expect(currentStreak(user(), DateTime(2026, 11, 29)), 0);
    });
  });

  test('daily XP adds up within a day and starts over on a new one', () {
    final profile = user(dailyDate: '2026-11-28', dailyXp: 40);
    expect(plan(profile: profile).sameDay, isTrue);
    expect(xpToday(profile, DateTime(2026, 11, 28)), 40);

    expect(plan(profile: profile, now: DateTime(2026, 11, 29)).sameDay, false);
    expect(xpToday(profile, DateTime(2026, 11, 29)), 0);
  });

  test('weekly XP starts over on a new UTC week', () {
    final profile = publicIn('2026-W48', 90);
    final sunday = DateTime.utc(2026, 11, 29, 23, 59).toLocal();
    final monday = DateTime.utc(2026, 11, 30, 0, 1).toLocal();

    expect(plan(publicProfile: profile, now: sunday).sameWeek, isTrue);
    final next = plan(publicProfile: profile, now: monday);
    expect((next.sameWeek, next.week), (false, '2026-W49'));
    expect(xpThisWeek(profile, sunday), 90);
    expect(xpThisWeek(profile, monday), 0);
  });

  group('unit progress', () {
    test('a passing round counts, up to 3', () {
      for (final (before, after, advanced) in [
        (0, 1, true),
        (2, 3, true),
        (3, 3, false),
      ]) {
        final update = plan(profile: user(units: {UnitId.treble: before}));
        expect((update.unitRounds, update.unitAdvanced), (after, advanced));
      }
    });

    test('a failing round does not', () {
      final update = plan(
        profile: user(units: {UnitId.treble: 1}),
        round: roundOf(5, 5),
      );
      expect((update.unitRounds, update.unitAdvanced), (1, false));
    });
  });

  group('writes', () {
    final fixture = jsonDecode(
      File('firebase-tests/fixtures/round_save.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    List<Map<String, Object>> asJson(ProgressUpdate update) => [
      for (final write in roundWrites('alice', update, _TestValues()))
        {'path': write.path, 'merge': write.merge, 'data': write.data},
    ];

    CompletedRound answers(Map<String, (int, int)> skills) => CompletedRound(
      unit: UnitId.treble,
      answers: [
        for (final MapEntry(key: id, value: (correct, wrong))
            in skills.entries) ...[
          for (var i = 0; i < correct; i++) SkillAnswer(id, correct: true),
          for (var i = 0; i < wrong; i++) SkillAnswer(id, correct: false),
        ],
      ],
    );

    test('contract: a first round is what the rules tests accept', () {
      final update = plan(
        round: answers({'read_treble_C4': (5, 1), 'read_treble_Fs4': (5, 0)}),
      );

      expect(asJson(update), fixture['firstRound']);
    });

    test('contract: a later round increments, with confusions', () {
      final update = plan(
        profile: user(
          streak: 1,
          lastPractice: '2026-11-28',
          dailyDate: '2026-11-28',
          dailyXp: 30,
          units: {UnitId.treble: 1},
        ),
        round: CompletedRound(
          unit: UnitId.treble,
          answers: const [
            SkillAnswer('read_treble_C4', correct: true),
            SkillAnswer('read_treble_C4', correct: false),
            SkillAnswer('interval_m3', correct: false, confusedWith: 'M3'),
            SkillAnswer('interval_m3', correct: false, confusedWith: 'M3'),
            SkillAnswer('interval_m3', correct: false, confusedWith: 'P4'),
          ],
        ),
      );

      expect(asJson(update), fixture['sameDayRound']);
    });

    test('a new day and week set totals instead of adding', () {
      final writes = roundWrites(
        'alice',
        plan(
          profile: user(dailyDate: '2026-11-20', dailyXp: 150),
          publicProfile: publicIn('2026-W47', 150),
        ),
        _TestValues(),
      );

      expect(writes[0].data['dailyXp'], 30);
      expect(writes[1].data['weeklyXp'], 30);
      expect(writes[0].data['totalXp'], {r'$increment': 30});
    });

    test('every skill written has an ID the rules accept', () {
      final update = plan(round: answers({'read_bass_Bb2': (1, 0)}));
      for (final id in update.skills.keys) {
        expect(SkillIds.isValid(id), isTrue, reason: id);
      }
    });
  });
}
