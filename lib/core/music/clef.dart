import 'package:final_proyect/core/music/pitch.dart';

/// A clef and where notes sit on its staff.
///
/// Positions are counted in steps: 0 is the bottom line, 1 the space above it,
/// and 8 the top line. Even steps are lines.
enum Clef {
  treble(
    bottomLine: Pitch(NoteLetter.e, 4),
    lowestReading: Pitch(NoteLetter.c, 4),
    highestReading: Pitch(NoteLetter.a, 5),
    anchorStep: 2, // The G4 line.
  ),
  bass(
    bottomLine: Pitch(NoteLetter.g, 2),
    lowestReading: Pitch(NoteLetter.e, 2),
    highestReading: Pitch(NoteLetter.c, 4),
    anchorStep: 6, // The F3 line.
  );

  const Clef({
    required this.bottomLine,
    required this.lowestReading,
    required this.highestReading,
    required this.anchorStep,
  });

  final Pitch bottomLine;

  /// The note-reading range from docs/PRODUCT.md.
  final Pitch lowestReading;
  final Pitch highestReading;

  /// The line the clef symbol is drawn on.
  final int anchorStep;

  static const topLineStep = 8;
  static const middleLineStep = 4;

  /// The steps a staff view has room to draw, with accidentals.
  static const lowestDrawableStep = -4;
  static const highestDrawableStep = 12;

  /// Where [pitch] is written. Accidentals don't move a note.
  int stepOf(Pitch pitch) => pitch.diatonicIndex - bottomLine.diatonicIndex;

  bool canDraw(Pitch pitch) {
    final step = stepOf(pitch);
    return step >= lowestDrawableStep && step <= highestDrawableStep;
  }

  /// The natural notes of the reading range, lowest first.
  List<Pitch> get readingNotes => [
    for (
      var i = lowestReading.diatonicIndex;
      i <= highestReading.diatonicIndex;
      i++
    )
      Pitch.fromDiatonicIndex(i),
  ];

  /// Steps of the ledger lines a note at [step] needs, nearest the staff first.
  static List<int> ledgerSteps(int step) => [
    for (var line = -2; line >= step; line -= 2) line,
    for (var line = topLineStep + 2; line <= step; line += 2) line,
  ];

  /// Stems go up below the middle line, and down on it or above.
  static bool stemUp(int step) => step < middleLineStep;
}
