import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/melody/domain/melody_catalog.dart';
import 'package:final_proyect/features/melody/domain/melody_practice.dart';
import 'package:flutter_test/flutter_test.dart';

final _piece = MelodyCatalog.odeToJoy;

String _bar(int number) => _piece.bars[number - 1]
    .map((note) => '${note.pitch.code}:${note.value.eighths}')
    .join(' ');

Pitch _key(String code) => Pitch.parse(code);

void main() {
  group('Ode to Joy', () {
    test('every bar holds exactly four beats', () {
      expect(_piece.bars, hasLength(16));
      for (final (index, bar) in _piece.bars.indexed) {
        expect(
          bar.fold(0, (sum, note) => sum + note.value.eighths),
          Melody.eighthsPerBar,
          reason: 'bar ${index + 1}',
        );
      }
    });

    test('has a sample for every note, and no accidentals', () {
      for (final note in _piece.notes) {
        expect(PianoSamples.covers(note.pitch), isTrue);
        // The staff can't draw them yet.
        expect(note.pitch.accidental, Accidental.natural);
      }
    });

    test('stays between G3 and G4', () {
      final midis = _piece.notes.map((note) => note.pitch.midi);
      expect(midis.reduce((a, b) => a < b ? a : b), _key('G3').midi);
      expect(midis.reduce((a, b) => a > b ? a : b), _key('G4').midi);
    });

    test('the phrases', () {
      expect(_bar(1), 'E4:2 E4:2 F4:2 G4:2');
      expect(_bar(4), 'E4:3 D4:1 D4:4');
      expect(_bar(8), 'D4:3 C4:1 C4:4');
      expect(_bar(10), 'D4:2 E4:1 F4:1 E4:2 C4:2');
      expect(_bar(12), 'C4:2 D4:2 G3:4');
      // The first phrase returns in the second and the last.
      for (final bar in [1, 2, 3]) {
        expect(_bar(bar + 4), _bar(bar));
        expect(_bar(bar + 12), _bar(bar));
      }
      expect(_bar(16), _bar(8));
    });

    test('the timeline follows the rhythm without gaps', () {
      final timeline = _piece.timeline;
      expect(timeline, hasLength(_piece.notes.length));
      expect(timeline.first.start, Duration.zero);
      for (var i = 1; i < timeline.length; i++) {
        expect(
          timeline[i].start,
          timeline[i - 1].start + timeline[i - 1].length,
        );
      }
      // 16 bars of 4 beats at 600 ms.
      expect(
        timeline.last.start + timeline.last.length,
        const Duration(milliseconds: 16 * 4 * 600),
      );
      // Bar 4: a dotted quarter, an eighth and a half note.
      expect(
        [for (final note in timeline.skip(12).take(3)) note.length],
        const [
          Duration(milliseconds: 900),
          Duration(milliseconds: 300),
          Duration(milliseconds: 1200),
        ],
      );
    });
  });

  group('practice', () {
    test('only the right key moves on, in any octave', () {
      final practice = MelodyPractice(_piece);
      expect(practice.hasStarted, isFalse);
      expect(practice.expected, _key('E4'));

      expect(practice.answer(_key('F4'))!.correct, isFalse);
      expect(practice.index, 0);
      expect(practice.missedCurrent, isTrue);
      expect(practice.hasStarted, isTrue);
      expect(practice.answer(_key('D4'))!.correct, isFalse);
      expect(practice.mistakes, 2);

      final right = practice.answer(_key('E5'))!;
      expect(right.correct, isTrue);
      expect(right.note, _key('E4'));
      expect(practice.index, 1);
      expect(practice.missedCurrent, isFalse);
      // The first note needed more than one try.
      expect(practice.firstTry, 0);
    });

    test('a pressed key sounds in the written note\'s octave', () {
      final practice = MelodyPractice(_piece);
      expect(practice.soundFor(_key('C4')), _key('C4'));
      expect(practice.soundFor(_key('Fs5')), _key('Fs4'));
      // Up to the low G.
      while (practice.expected != _key('G3')) {
        practice.answer(practice.expected);
      }
      expect(practice.soundFor(_key('G4')), _key('G3'));
      expect(practice.soundFor(_key('A4')), _key('A3'));
    });

    test('finishes after the last note, and can start again', () {
      final practice = MelodyPractice(_piece)..answer(_key('C4'));
      while (!practice.isFinished) {
        practice.answer(practice.expected);
      }
      expect(practice.index, practice.length);
      expect(practice.firstTry, practice.length - 1);
      expect(practice.mistakes, 1);
      expect(practice.answer(_key('C4')), isNull);

      practice.restart();
      expect(practice.index, 0);
      expect(practice.mistakes, 0);
      expect(practice.firstTry, 0);
      expect(practice.feedback, isNull);
      expect(practice.hasStarted, isFalse);
    });
  });
}
