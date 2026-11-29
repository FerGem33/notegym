import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:flutter_test/flutter_test.dart';

/// Written out from music theory, not computed from the code under test.
/// Step 0 is the bottom line, 8 the top line; even steps are lines.
const _positions = {
  Clef.treble: {
    'C4': -2, 'D4': -1, 'E4': 0, 'F4': 1, 'G4': 2, 'A4': 3, 'B4': 4, //
    'C5': 5, 'D5': 6, 'E5': 7, 'F5': 8, 'G5': 9, 'A5': 10,
  },
  Clef.bass: {
    'E2': -2, 'F2': -1, 'G2': 0, 'A2': 1, 'B2': 2, 'C3': 3, 'D3': 4, //
    'E3': 5, 'F3': 6, 'G3': 7, 'A3': 8, 'B3': 9, 'C4': 10,
  },
};

void main() {
  for (final MapEntry(key: clef, value: positions) in _positions.entries) {
    group(clef.name, () {
      test('places every note of the reading range', () {
        expect(
          clef.readingNotes.map((note) => note.code),
          orderedEquals(positions.keys),
        );
        positions.forEach((code, step) {
          expect(clef.stepOf(Pitch.parse(code)), step, reason: code);
          expect(clef.canDraw(Pitch.parse(code)), isTrue, reason: code);
        });
      });

      test('accidentals do not move a note', () {
        for (final code in positions.keys) {
          final sharp = Pitch.parse(
            code.replaceFirstMapped(
              RegExp(r'^[A-G]'),
              (match) => '${match[0]}s',
            ),
          );
          expect(clef.stepOf(sharp), positions[code], reason: sharp.code);
        }
      });
    });
  }

  test('the clef symbols mark G4 and F3', () {
    expect(Clef.treble.stepOf(Pitch.parse('G4')), Clef.treble.anchorStep);
    expect(Clef.bass.stepOf(Pitch.parse('F3')), Clef.bass.anchorStep);
  });

  test('ledger lines', () {
    expect(Clef.ledgerSteps(4), isEmpty);
    // Just outside the staff needs none.
    expect(Clef.ledgerSteps(-1), isEmpty);
    expect(Clef.ledgerSteps(9), isEmpty);
    expect(Clef.ledgerSteps(-2), [-2]);
    expect(Clef.ledgerSteps(-3), [-2]);
    expect(Clef.ledgerSteps(-4), [-2, -4]);
    expect(Clef.ledgerSteps(10), [10]);
    expect(Clef.ledgerSteps(11), [10]);
    expect(Clef.ledgerSteps(12), [10, 12]);
  });

  test('stems go up below the middle line, otherwise down', () {
    expect(Clef.stemUp(-2), isTrue);
    expect(Clef.stemUp(3), isTrue);
    expect(Clef.stemUp(4), isFalse);
    expect(Clef.stemUp(10), isFalse);
  });

  test('draws from step -4 to 12', () {
    expect(Clef.treble.canDraw(Pitch.parse('A3')), isTrue);
    expect(Clef.treble.canDraw(Pitch.parse('G3')), isFalse);
    expect(Clef.treble.canDraw(Pitch.parse('C6')), isTrue);
    expect(Clef.treble.canDraw(Pitch.parse('D6')), isFalse);
    expect(Clef.bass.canDraw(Pitch.parse('C2')), isTrue);
    expect(Clef.bass.canDraw(Pitch.parse('E4')), isTrue);
    expect(Clef.bass.canDraw(Pitch.parse('F4')), isFalse);
  });
}
