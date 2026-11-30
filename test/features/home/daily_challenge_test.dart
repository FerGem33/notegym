import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:final_proyect/features/home/domain/daily_challenge.dart';
import 'package:final_proyect/features/note_reading/domain/note_round.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/data/round_writes.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/domain/progress_update.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter_test/flutter_test.dart';

const _today = '2026-11-28';
const _newAccount = LessonPath({});
const _allReading = LessonPath({UnitId.treble: 3, UnitId.bass: 3});

CompletedRound challengeRound(int correct, int wrong, {String date = _today}) =>
    CompletedRound.dailyChallenge(
      date: date,
      answers: [
        for (var i = 0; i < correct + wrong; i++)
          SkillAnswer('read_treble_C4', correct: i < correct),
      ],
    );

ProgressUpdate plan(CompletedRound round, {String? rewarded}) => planProgress(
  user: UserProfile(
    displayName: 'Ana',
    language: 'en',
    challengeDate: rewarded,
    unitProgress: const {UnitId.treble: 1},
  ),
  publicProfile: const PublicProfile(
    displayName: 'Ana',
    friendCode: 'ABCD2345',
    weekId: '2026-W48',
  ),
  round: round,
  now: DateTime(2026, 11, 28, 12),
);

class _TestValues implements ServerValues {
  @override
  Object increment(int amount) => {r'$increment': amount};

  @override
  Object serverTimestamp() => r'$serverTimestamp';
}

NoteRound startChallenge() {
  final challenge = DailyChallenge.forDay(_today, _newAccount);
  return NoteRound.dailyChallenge(
    date: challenge.date,
    questions: challenge.questions,
  )..start();
}

void main() {
  group('generation', () {
    test('20 notes, the same all day, different on another day', () {
      final first = DailyChallenge.forDay(_today, _allReading);
      expect(first.questions, hasLength(20));
      expect(
        DailyChallenge.forDay(_today, _allReading).questions,
        first.questions,
      );
      expect(
        DailyChallenge.forDay('2026-11-29', _allReading).questions,
        isNot(first.questions),
      );
    });

    test('uses only unlocked reading content', () {
      for (final (path, contents) in [
        (_newAccount, [ReadingContent.treble]),
        (
          const LessonPath({UnitId.treble: 3}),
          [ReadingContent.treble, ReadingContent.bass],
        ),
        (_allReading, ReadingContent.values),
      ]) {
        final allowed = {for (final c in contents) ...c.questions};
        // Many days, so every allowed content gets a chance to appear.
        final asked = <ReadingQuestion>{
          for (var day = 1; day <= 30; day++)
            ...DailyChallenge.forDay(
              '2026-11-${'$day'.padLeft(2, '0')}',
              path,
            ).questions,
        };
        expect(DailyChallenge.forDay(_today, path).contents, contents);
        expect(allowed.containsAll(asked), isTrue);
        for (final content in contents) {
          expect(asked.any(content.questions.contains), isTrue);
        }
      }
    });

    test('never asks the same key on the same clef twice in a row', () {
      for (var day = 1; day <= 31; day++) {
        final questions = DailyChallenge.forDay(
          '2026-12-${'$day'.padLeft(2, '0')}',
          _newAccount,
        ).questions;
        for (var i = 1; i < questions.length; i++) {
          expect(questions[i].pitch.midi, isNot(questions[i - 1].pitch.midi));
        }
      }
    });
  });

  group('round', () {
    test('asks the notes in order and ends after the last feedback', () {
      final challenge = DailyChallenge.forDay(_today, _newAccount);
      final round = startChallenge();

      for (final (i, question) in challenge.questions.indexed) {
        expect(round.question, question, reason: 'note ${i + 1}');
        expect(round.answer(question.pitch)!.correct, isTrue);
        expect(round.phase, RoundPhase.playing);
        round.advance(NoteRound.correctPause);
      }

      expect(round.phase, RoundPhase.finished);
      expect(round.remaining, greaterThan(Duration.zero));
      expect(round.result.unit, isNull);
      expect(round.result.challengeDate, _today);
      expect(round.result.completesChallenge, isTrue);
    });

    test('also ends when the time runs out', () {
      final round = startChallenge()..advance(NoteRound.length);
      expect(round.phase, RoundPhase.finished);
      expect(round.result.completesChallenge, isFalse);
    });

    test('a normal round has no note limit', () {
      final round = NoteRound(ReadingContent.treble, Random(1))..start();
      for (var i = 0; i < 25; i++) {
        round
          ..answer(round.question.pitch)
          ..advance(NoteRound.correctPause);
      }
      expect(round.phase, RoundPhase.playing);
    });
  });

  group('reward', () {
    test('needs all 20 notes with 80% or more', () {
      for (final (correct, wrong, completes) in [
        (20, 0, true),
        (16, 4, true),
        (15, 5, false),
        // Perfect, but one note short.
        (19, 0, false),
      ]) {
        final update = plan(challengeRound(correct, wrong));
        expect(update.rewardsChallenge, completes, reason: '$correct/$wrong');
      }
    });

    test('adds 40 XP to the round and stores the date', () {
      final update = plan(challengeRound(20, 0));
      expect(update.xp, 20 * 2 + 10 + 40);
      expect(update.challengeDate, _today);
    });

    test('only once a day', () {
      final again = plan(challengeRound(20, 0), rewarded: _today);
      expect(again.rewardsChallenge, isFalse);
      expect(again.xp, 50);

      final nextDay = plan(challengeRound(20, 0), rewarded: '2026-11-27');
      expect(nextDay.rewardsChallenge, isTrue);
    });

    test('rewards the day it was generated for, even past midnight', () {
      final update = plan(challengeRound(20, 0, date: '2026-11-27'));
      expect(update.challengeDate, '2026-11-27');
      // Practice counts for the day it finished.
      expect(update.today, _today);
    });

    test('counts toward no unit, but keeps the streak', () {
      final update = plan(challengeRound(20, 0));
      expect(update.unit, isNull);
      expect(update.unitAdvanced, isFalse);
      expect(update.streakCount, 1);
    });

    test('a unit round never earns it', () {
      final update = plan(
        CompletedRound(
          unit: UnitId.treble,
          answers: challengeRound(20, 0).answers,
        ),
      );
      expect(update.rewardsChallenge, isFalse);
      expect(update.xp, 50);
    });

    test('contract: the writes are what the rules tests accept', () {
      final fixture = jsonDecode(
        File('firebase-tests/fixtures/round_save.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final writes = roundWrites(
        'alice',
        plan(challengeRound(18, 2)),
        _TestValues(),
      );

      expect([
        for (final write in writes)
          {'path': write.path, 'merge': write.merge, 'data': write.data},
      ], fixture['challengeRound']);
    });
  });
}
