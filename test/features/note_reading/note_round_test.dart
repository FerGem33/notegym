import 'dart:math';

import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/features/note_reading/domain/note_round.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter_test/flutter_test.dart';

NoteRound started([ReadingContent content = ReadingContent.treble]) =>
    NoteRound(content, Random(1))..start();

/// A piano key (always in octave 4) for the right or a wrong answer.
Pitch keyFor(NoteRound round, {bool right = true}) =>
    Pitch.fromMidi(60 + (round.question.keyClass + (right ? 0 : 1)) % 12);

ReadingQuestion question(Clef clef, String code) =>
    ReadingQuestion(clef, Pitch.parse(code));

void main() {
  group('content', () {
    test('clef contents ask the naturals of the reading range', () {
      expect(
        ReadingContent.treble.questions.map((q) => q.pitch.code),
        Clef.treble.readingNotes.map((p) => p.code),
      );
      expect(ReadingContent.treble.questions, hasLength(13));
      expect(ReadingContent.bass.questions, hasLength(13));
      expect(
        ReadingContent.bass.questions.every((q) => q.clef == Clef.bass),
        isTrue,
      );
    });

    test('accidentals ask only black keys, in both clefs and spellings', () {
      final questions = ReadingContent.accidentals.questions;
      expect(questions.map((q) => q.clef).toSet(), {Clef.treble, Clef.bass});
      const blackKeys = {1, 3, 6, 8, 10};
      for (final q in questions) {
        expect(blackKeys, contains(q.keyClass), reason: '$q');
        expect(q.pitch.accidental, isNot(Accidental.natural));
      }
      final codes = questions.map((q) => q.skillId).toSet();
      expect(codes, containsAll(['read_treble_Cs4', 'read_treble_Db4']));
      for (final odd in ['Es4', 'Fb4', 'Bs4', 'Cb5']) {
        expect(codes, isNot(contains('read_treble_$odd')));
      }
    });

    test('every question can be drawn, heard and saved', () {
      for (final content in ReadingContent.values) {
        for (final q in content.questions) {
          expect(q.clef.canDraw(q.pitch), isTrue, reason: '$q');
          expect(PianoSamples.covers(q.pitch), isTrue, reason: '$q');
          expect(SkillIds.isValid(q.skillId), isTrue, reason: '$q');
          // Every key that could be pressed has a sound.
          for (var midi = 60; midi < 72; midi++) {
            expect(
              PianoSamples.covers(q.soundFor(Pitch.fromMidi(midi))),
              isTrue,
              reason: '$q key $midi',
            );
          }
        }
      }
    });

    test('contents map to their lesson units', () {
      expect(ReadingContent.values.map((c) => c.unit), [
        UnitId.treble,
        UnitId.bass,
        UnitId.accidentals,
      ]);
    });
  });

  group('answers and sound', () {
    test('the right note counts in any octave', () {
      final e2 = question(Clef.bass, 'E2');
      for (final key in ['E2', 'E4', 'E5']) {
        expect(e2.isAnsweredBy(Pitch.parse(key)), isTrue, reason: key);
      }
      expect(e2.isAnsweredBy(Pitch.parse('F2')), isFalse);
    });

    test('either spelling of a black key is the same answer', () {
      final flat = question(Clef.treble, 'Db4');
      // The piano reports sharps.
      expect(flat.isAnsweredBy(Pitch.parse('Cs4')), isTrue);
    });

    test('keys sound in the written note\'s octave', () {
      final e2 = question(Clef.bass, 'E2');
      // The right key on the one-octave piano sounds as the written note.
      expect(e2.soundFor(Pitch.parse('E4')), Pitch.parse('E2'));
      // Wrong keys sound in that octave too.
      expect(e2.soundFor(Pitch.parse('B4')), Pitch.parse('B2'));
      expect(
        question(Clef.bass, 'C4').soundFor(Pitch.parse('C4')),
        Pitch.parse('C4'),
      );
      expect(
        question(Clef.treble, 'A5').soundFor(Pitch.parse('A4')),
        Pitch.parse('A5'),
      );
      expect(
        question(Clef.treble, 'Bb4').soundFor(Pitch.parse('As4')).midi,
        Pitch.parse('Bb4').midi,
      );
    });
  });

  group('generator', () {
    for (final content in ReadingContent.values) {
      test('${content.name}: no immediate repeats, and asks everything', () {
        final generator = QuestionGenerator(content, Random(7));
        final seen = <ReadingQuestion>{};
        ReadingQuestion? previous;
        for (var i = 0; i < 2000; i++) {
          final next = generator.next();
          if (previous != null && previous.clef == next.clef) {
            // Not even the same key with another spelling.
            expect(next.pitch.midi, isNot(previous.pitch.midi));
          }
          seen.add(next);
          previous = next;
        }
        expect(seen, content.questions.toSet());
      });
    }

    test('the same seed gives the same questions', () {
      List<ReadingQuestion> run() {
        final generator = QuestionGenerator(ReadingContent.bass, Random(3));
        return [for (var i = 0; i < 20; i++) generator.next()];
      }

      expect(run(), run());
    });
  });

  group('round', () {
    const second = Duration(seconds: 1);

    test('waits to start', () {
      final round = NoteRound(ReadingContent.treble, Random(1));
      expect(round.phase, RoundPhase.ready);
      expect(round.answer(keyFor(round)), isNull);
      round.advance(second * 90);
      expect(round.remaining, NoteRound.length);
    });

    test('lasts 60 seconds', () {
      final round = started();
      round.advance(const Duration(milliseconds: 59999));
      expect(round.phase, RoundPhase.playing);
      round.advance(const Duration(milliseconds: 1));
      expect(round.phase, RoundPhase.finished);
      expect(round.remaining, Duration.zero);
      expect(round.answer(keyFor(round)), isNull);
    });

    test('only the first key for each note counts', () {
      final round = started();
      expect(round.answer(keyFor(round, right: false))!.correct, isFalse);
      expect(round.answer(keyFor(round)), isNull);
      expect((round.answered, round.correct), (1, 0));
    });

    test('feedback stays longer after a mistake, then moves on', () {
      for (final right in [true, false]) {
        final round = started();
        final first = round.question;
        round.answer(keyFor(round, right: right));
        final pause = right ? NoteRound.correctPause : NoteRound.wrongPause;

        round.advance(pause - const Duration(milliseconds: 1));
        expect(round.question, first);
        expect(round.feedback, isNotNull);

        round.advance(const Duration(milliseconds: 1));
        expect(round.question, isNot(first));
        expect(round.feedback, isNull);
      }
      expect(NoteRound.wrongPause > NoteRound.correctPause, isTrue);
    });

    test('pausing stops the clock and takes no answers', () {
      final round = started()..pause();
      round.advance(second * 100);
      expect(round.remaining, NoteRound.length);
      expect(round.answer(keyFor(round)), isNull);

      round.resume();
      round.advance(second);
      expect(round.remaining, const Duration(seconds: 59));
    });

    test('counts correct answers in a row and builds the result', () {
      final round = started(ReadingContent.bass);
      for (final right in [true, true, false, true]) {
        round.answer(keyFor(round, right: right));
        round.advance(NoteRound.wrongPause);
      }
      expect((round.correct, round.answered, round.run), (3, 4, 1));

      round.advance(NoteRound.length);
      final result = round.result;
      expect(result.unit, UnitId.bass);
      expect((result.correct, result.answered, result.xp), (3, 4, 6));
      expect(
        result.answers.every((a) => a.skillId.startsWith('read_bass_')),
        isTrue,
      );
    });
  });
}
