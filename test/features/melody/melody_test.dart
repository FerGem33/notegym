import 'dart:io';
import 'dart:ui';

import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/melody/domain/melody_catalog.dart';
import 'package:final_proyect/features/melody/domain/melody_practice.dart';
import 'package:final_proyect/features/melody/presentation/melody_labels.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

final _piece = MelodyCatalog.odeToJoy;

String _bar(int number, [Melody? piece]) => (piece ?? _piece).bars[number - 1]
    .map((note) => '${note.pitch.code}:${note.value.eighths}')
    .join(' ');

Pitch _key(String code) => Pitch.parse(code);

/// The signs written in a bar, with `-` for none.
String _signs(Melody piece, int number) {
  final before = piece.bars
      .take(number - 1)
      .fold(0, (sum, bar) => sum + bar.length);
  return piece.writtenAccidentals
      .skip(before)
      .take(piece.bars[number - 1].length)
      .map((sign) => sign?.name ?? '-')
      .join(' ');
}

void main() {
  test('the catalog has four public domain pieces and two originals', () {
    expect(MelodyCatalog.all.map((piece) => piece.id), [
      'ode_to_joy',
      'lantern_path',
      'over_the_ridge',
      'morning_mood',
      'minuet_in_g',
      'mountain_king',
    ]);
    for (final piece in MelodyCatalog.all) {
      expect(MelodyCatalog.byId(piece.id), same(piece));
    }
    expect(MelodyCatalog.byId('unknown'), isNull);
  });

  test('every piece has its origin recorded', () {
    final record = File('docs/MELODIES.md').readAsStringSync();
    for (final language in ['en', 'es']) {
      final l10n = lookupAppLocalizations(Locale(language));
      final names = MelodyCatalog.all.map(l10n.melodyPieceName).toList();
      expect(names.toSet(), hasLength(names.length));
      for (final piece in MelodyCatalog.all) {
        expect(l10n.melodyPieceCredit(piece), isNotEmpty);
        if (language == 'en') {
          expect(
            record,
            contains('## ${l10n.melodyPieceName(piece)}\n'),
            reason: piece.id,
          );
        }
      }
    }
  });

  for (final piece in MelodyCatalog.all) {
    group(piece.id, () {
      test('every bar is as long as its time signature says', () {
        for (final (index, bar) in piece.bars.indexed) {
          expect(
            bar.fold(0, (sum, note) => sum + note.value.eighths),
            piece.eighthsPerBar,
            reason: 'bar ${index + 1}',
          );
        }
      });

      test('has a sample for every note, and a staff position', () {
        for (final note in piece.notes) {
          expect(PianoSamples.covers(note.pitch), isTrue);
          // Two ledger lines below to one above the treble staff.
          expect(
            Clef.treble.stepOf(note.pitch),
            inInclusiveRange(-5, 10),
            reason: note.pitch.code,
          );
        }
      });

      test('the timeline follows the rhythm without gaps', () {
        final timeline = piece.timeline;
        expect(timeline, hasLength(piece.notes.length));
        expect(timeline.first.start, Duration.zero);
        for (var i = 1; i < timeline.length; i++) {
          expect(
            timeline[i].start,
            timeline[i - 1].start + timeline[i - 1].length,
          );
        }
        expect(
          timeline.last.start + timeline.last.length,
          (piece.quarter ~/ 2) * (piece.bars.length * piece.eighthsPerBar),
        );
      });

      test('the practice can be finished', () {
        final practice = MelodyPractice(piece);
        while (!practice.isFinished) {
          expect(
            practice.soundFor(practice.expected).midi,
            practice.expected.midi,
          );
          expect(practice.answer(practice.expected)!.correct, isTrue);
        }
        expect(practice.firstTry, piece.notes.length);
      });
    });
  }

  group('Ode to Joy', () {
    test('stays between G3 and G4', () {
      final midis = _piece.notes.map((note) => note.pitch.midi);
      expect(midis.reduce((a, b) => a < b ? a : b), _key('G3').midi);
      expect(midis.reduce((a, b) => a > b ? a : b), _key('G4').midi);
      expect(_piece.writtenAccidentals.nonNulls, isEmpty);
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

    test('bar 4 is a dotted quarter, an eighth and a half note', () {
      expect(
        [for (final note in _piece.timeline.skip(12).take(3)) note.length],
        const [
          Duration(milliseconds: 900),
          Duration(milliseconds: 300),
          Duration(milliseconds: 1200),
        ],
      );
    });
  });

  test('morning mood: 6/8, natural notes, written twice', () {
    final piece = MelodyCatalog.morningMood;
    expect((piece.beatsPerBar, piece.beatUnit), (6, 8));
    expect(piece.eighthsPerBar, 6);
    expect(piece.bars, hasLength(8));
    expect(piece.writtenAccidentals.nonNulls, isEmpty);
    expect(_bar(1, piece), 'G4:1 E4:1 D4:1 C4:1 D4:1 E4:1');
    expect(_bar(4, piece), 'G4:1 E4:1 D4:1 C4:3');
    for (var bar = 1; bar <= 4; bar++) {
      expect(_bar(bar + 4, piece), _bar(bar, piece));
    }
  });

  test('the minuet: F sharp comes from the key signature', () {
    final piece = MelodyCatalog.minuetInG;
    expect(piece.beatsPerBar, 3);
    expect(piece.bars, hasLength(16));
    // No F is natural, and so no sign is ever written.
    for (final note in piece.notes) {
      expect(
        note.pitch.accidental,
        note.pitch.letter == NoteLetter.f
            ? Accidental.sharp
            : Accidental.natural,
      );
    }
    expect(piece.writtenAccidentals.nonNulls, isEmpty);
    expect(_bar(3, piece), 'E5:2 C5:1 D5:1 E5:1 Fs5:1');
    expect(_bar(8, piece), 'A4:6');
    expect(_bar(16, piece), 'G4:6');
    for (var bar = 1; bar <= 6; bar++) {
      expect(_bar(bar + 8, piece), _bar(bar, piece));
    }
  });

  test('the mountain king: signs last until the bar ends', () {
    final piece = MelodyCatalog.mountainKing;
    expect(_bar(2, piece), 'Ds4:1 B3:1 Ds4:2 D4:1 Bb3:1 D4:2');
    // The second D sharp needs no sign; the D after it needs a natural, and
    // only the first one.
    expect(_signs(piece, 2), 'sharp - - natural flat -');
    for (final bar in [1, 3, 4]) {
      expect(_signs(piece, bar).replaceAll(RegExp('[- ]'), ''), isEmpty);
    }
    for (var bar = 1; bar <= 4; bar++) {
      expect(_bar(bar + 4, piece), _bar(bar, piece));
      expect(_signs(piece, bar + 4), _signs(piece, bar));
    }
  });

  test('a sign applies to one octave, and can cancel the key signature', () {
    const f4 = Pitch(NoteLetter.f, 4);
    const f5 = Pitch(NoteLetter.f, 5);
    const fSharp4 = Pitch(NoteLetter.f, 4, Accidental.sharp);
    const piece = Melody(
      id: 'signs',
      quarter: Duration(milliseconds: 500),
      keySignature: KeySignature.oneSharp,
      bars: [
        [
          MelodyNote(f4, NoteValue.quarter),
          MelodyNote(f5, NoteValue.quarter),
          MelodyNote(f4, NoteValue.quarter),
          MelodyNote(fSharp4, NoteValue.quarter),
        ],
        [MelodyNote(fSharp4, NoteValue.half)],
      ],
    );
    expect(piece.writtenAccidentals, [
      Accidental.natural,
      Accidental.natural,
      null,
      Accidental.sharp,
      null,
    ]);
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
