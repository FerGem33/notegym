import 'dart:math';

import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/music/interval.dart';
import 'package:final_proyect/features/intervals/domain/interval_level.dart';
import 'package:final_proyect/features/intervals/domain/interval_round.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter_test/flutter_test.dart';

IntervalRound newRound([IntervalLevel level = IntervalLevel.third]) =>
    IntervalRound(level, Random(1));

MusicInterval wrongFor(IntervalRound round) => round.level.intervals.firstWhere(
  (interval) => interval != round.question.interval,
);

void main() {
  group('levels', () {
    test('start small and only add intervals', () {
      expect(IntervalLevel.first.intervals.map((i) => i.id), [
        'M2', 'M3', 'P5', 'P8', //
      ]);
      expect(IntervalLevel.second.intervals.map((i) => i.id), [
        'm2', 'M2', 'm3', 'M3', 'P4', 'P5', 'P8', //
      ]);
      expect(IntervalLevel.third.intervals, MusicInterval.values);
      for (var i = 1; i < IntervalLevel.values.length; i++) {
        expect(
          IntervalLevel.values[i].intervals,
          containsAll(IntervalLevel.values[i - 1].intervals),
        );
      }
    });

    test('follow the passing rounds of the unit', () {
      expect(IntervalLevel.forPassingRounds(0), IntervalLevel.first);
      expect(IntervalLevel.forPassingRounds(1), IntervalLevel.second);
      expect(IntervalLevel.forPassingRounds(2), IntervalLevel.third);
      expect(IntervalLevel.forPassingRounds(3), IntervalLevel.third);
      expect(IntervalLevel.forPassingRounds(-1), IntervalLevel.first);
    });
  });

  group('generator', () {
    for (final level in IntervalLevel.values) {
      test('${level.name}: in range, never the same question twice', () {
        final generator = IntervalGenerator(level, Random(5));
        final intervals = <MusicInterval>{};
        final roots = <int>{};
        var sameIntervalInARow = false;
        IntervalQuestion? previous;
        for (var i = 0; i < 3000; i++) {
          final question = generator.next();
          expect(question, isNot(previous));
          sameIntervalInARow |= question.interval == previous?.interval;
          final [low, high] = question.notes;
          expect(low, question.root);
          expect(high.midi - low.midi, question.interval.semitones);
          expect(PianoSamples.covers(low), isTrue);
          expect(PianoSamples.covers(high), isTrue);
          intervals.add(question.interval);
          roots.add(low.midi);
          previous = question;
        }
        expect(intervals, level.intervals.toSet());
        expect(roots, {for (var midi = 48; midi <= 71; midi++) midi});
        // Ruling it out would give the next answer away.
        expect(sameIntervalInARow, isTrue);
      });
    }

    test('even the highest root with an octave has a sample', () {
      expect(
        IntervalGenerator.highestRoot + MusicInterval.octave.semitones,
        lessThanOrEqualTo(PianoSamples.highestMidi),
      );
    });
  });

  group('round', () {
    test('ten questions, moving on only after an answer', () {
      final round = newRound();
      for (var number = 1; number <= 10; number++) {
        expect(round.questionNumber, number);
        final question = round.question;
        round.next();
        expect(round.question, question, reason: 'not answered yet');

        round.answer(round.question.interval);
        expect(round.questionNumber, number);
        expect(round.isLastQuestion, number == 10);
        expect(round.isFinished, isFalse);
        round.next();
      }
      expect(round.isFinished, isTrue);
      expect(round.answer(MusicInterval.octave), isNull);
      round.next();
      expect(round.answered, 10);
    });

    test('one answer per question, from the offered intervals', () {
      final round = newRound(IntervalLevel.first);
      expect(round.answer(MusicInterval.tritone), isNull);

      final feedback = round.answer(wrongFor(round))!;
      expect(feedback.correct, isFalse);
      expect(feedback.expected, round.question.interval);
      expect(round.answer(round.question.interval), isNull);
      expect((round.answered, round.correct), (1, 0));
    });

    test('confusions record what was chosen instead of what was asked', () {
      final round = newRound();
      final expected = <String, Map<String, int>>{};
      for (var i = 0; i < 10; i++) {
        final asked = round.question;
        final right = i.isEven;
        final choice = right ? asked.interval : wrongFor(round);
        round.answer(choice);
        final counts = expected.putIfAbsent(asked.skillId, () => {});
        if (!right) counts[choice.id] = (counts[choice.id] ?? 0) + 1;
        round.next();
      }

      final tallies = tallyBySkill(round.result.answers);

      expect(tallies.keys, expected.keys);
      for (final MapEntry(:key, :value) in expected.entries) {
        expect(tallies[key]!.confusions, value, reason: key);
        expect(
          tallies[key]!.confusions.keys,
          isNot(contains(key.split('_')[1])),
        );
      }
    });

    test('scores like every exercise: 2 XP each, bonus at 8 of 10', () {
      for (final (rightAnswers, xp, passes) in [
        (10, 30, true),
        (8, 26, true),
        (7, 14, false),
        (0, 0, false),
      ]) {
        final round = newRound();
        for (var i = 0; i < 10; i++) {
          round.answer(
            i < rightAnswers ? round.question.interval : wrongFor(round),
          );
          round.next();
        }
        final result = round.result;
        expect(result.unit, UnitId.intervals);
        expect((result.xp, result.passes), (xp, passes));
      }
    });
  });
}
