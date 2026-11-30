import 'dart:math';

import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/music/chord.dart';
import 'package:final_proyect/features/chords/domain/chord_round.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter_test/flutter_test.dart';

ChordQuality _other(ChordQuality quality) =>
    ChordQuality.values.firstWhere((value) => value != quality);

/// Repeats the same two numbers, then moves to others.
class _Stuck implements Random {
  final _values = [0, 0, 0, 0, 1, 2];
  var _next = 0;

  @override
  int nextInt(int max) => _values[_next++];

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  double nextDouble() => throw UnimplementedError();
}

void main() {
  group('generator', () {
    test('asks every quality on every root, within the samples', () {
      final generator = ChordGenerator(Random(7));
      final qualities = <ChordQuality>{};
      final roots = <int>{};
      for (var i = 0; i < 2000; i++) {
        final question = generator.next();
        qualities.add(question.quality);
        roots.add(question.root.midi);
        expect(question.notes, hasLength(3));
        expect(question.notes.every(PianoSamples.covers), isTrue);
      }
      expect(qualities, ChordQuality.values.toSet());
      expect(roots, {for (var midi = 48; midi <= 71; midi++) midi});
    });

    test('never repeats the previous question exactly', () {
      final generator = ChordGenerator(_Stuck());
      final first = generator.next();
      // The second draw is the same, so it draws again.
      expect(generator.next(), isNot(first));
    });

    test('may ask the same quality twice in a row, on another root', () {
      final generator = ChordGenerator(Random(3));
      var previous = generator.next();
      var sameQuality = 0;
      for (var i = 0; i < 500; i++) {
        final question = generator.next();
        expect(question, isNot(previous));
        if (question.quality == previous.quality) sameQuality++;
        previous = question;
      }
      expect(sameQuality, greaterThan(0));
    });
  });

  group('round', () {
    test('takes one answer per question', () {
      final round = ChordRound(Random(1));
      final expected = round.question.quality;

      final feedback = round.answer(_other(expected))!;

      expect(feedback.correct, isFalse);
      expect(feedback.expected, expected);
      expect(round.answer(expected), isNull);
      expect(round.answered, 1);
      expect(round.correct, 0);
      expect(round.questionNumber, 1);
    });

    test('moves on only after an answer', () {
      final round = ChordRound(Random(1));
      final first = round.question;
      round.next();
      expect(round.question, first);

      round.answer(first.quality);
      round.next();

      expect(round.question, isNot(first));
      expect(round.feedback, isNull);
      expect(round.questionNumber, 2);
    });

    test('ends after ten questions', () {
      final round = ChordRound(Random(1));
      for (var i = 0; i < ChordRound.length; i++) {
        expect(round.isFinished, isFalse);
        round.answer(round.question.quality);
        round.next();
      }

      expect(round.isFinished, isTrue);
      expect(round.questionNumber, 10);
      expect(round.answer(ChordQuality.major), isNull);
      expect(round.result.unit, UnitId.chords);
      expect(round.result.xp, 30);
    });

    test('counts confusions for the quality that was asked', () {
      final round = ChordRound(Random(5));
      final expected = <String, SkillTally>{};
      for (var i = 0; i < ChordRound.length; i++) {
        final quality = round.question.quality;
        final wrong = i.isEven;
        final choice = wrong ? _other(quality) : quality;
        final tally = expected.putIfAbsent(
          'chord_${quality.id}',
          SkillTally.new,
        )..attempts += 1;
        if (wrong) {
          tally.confusions.update(choice.id, (n) => n + 1, ifAbsent: () => 1);
        } else {
          tally.correct += 1;
        }
        round.answer(choice);
        round.next();
      }

      final tallies = tallyBySkill(round.result.answers);

      expect(tallies.keys, unorderedEquals(expected.keys));
      for (final MapEntry(:key, :value) in expected.entries) {
        expect(tallies[key]!.attempts, value.attempts, reason: key);
        expect(tallies[key]!.correct, value.correct, reason: key);
        expect(tallies[key]!.confusions, value.confusions, reason: key);
      }
    });
  });
}
