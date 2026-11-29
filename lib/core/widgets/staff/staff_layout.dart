import 'dart:ui';

import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/pitch.dart';

/// Where everything on a one-note staff goes. Distances are based on the
/// Bravura font's measurements, in staff spaces (the gap between two lines).
class StaffLayout {
  StaffLayout({required this.size, required this.clef, this.note})
    : assert(note == null || clef.canDraw(note), 'Note outside the staff view');

  /// Staff spaces that fit vertically: the staff's 4, plus 4 above and below
  /// for ledger lines, stems and accidentals.
  static const heightInSpaces = 12.0;
  static const _spacesBelow = 4.0;

  static const noteheadWidth = 1.18;
  static const sharpWidth = 0.996;
  static const flatWidth = 0.904;
  static const clefWidth = 2.736;
  // Wider than the ledger extension, so ledger lines never touch accidentals.
  static const _accidentalGap = 0.5;
  static const _ledgerExtension = 0.4;

  /// Where a stem meets the notehead, above or below its center.
  static const _stemAttach = 0.168;
  static const _stemLength = 3.5;

  static const staffLineThickness = 0.13;
  static const ledgerLineThickness = 0.16;
  static const stemThickness = 0.12;

  final Size size;
  final Clef clef;
  final Pitch? note;

  double get space => size.height / heightInSpaces;

  /// The vertical center of a staff step.
  double yOf(int step) =>
      size.height - (_spacesBelow * space) - step * space / 2;

  List<double> get lineYs => [
    for (var step = 0; step <= Clef.topLineStep; step += 2) yOf(step),
  ];

  double get lineStart => space;
  double get lineEnd => size.width - space;

  /// Left edge of the clef; its baseline is [clefBaseline].
  double get clefX => lineStart + space / 2;
  double get clefBaseline => yOf(clef.anchorStep);

  int? get step => note == null ? null : clef.stepOf(note!);

  /// Left edge of the notehead, centered in the room after the clef.
  double get noteX {
    final afterClef = clefX + clefWidth * space;
    return (afterClef + lineEnd) / 2 - noteheadWidth * space / 2;
  }

  double? get noteY => note == null ? null : yOf(step!);

  /// Left edge of the sharp or flat; null for naturals.
  double? get accidentalX {
    final width = switch (note?.accidental) {
      Accidental.sharp => sharpWidth,
      Accidental.flat => flatWidth,
      _ => null,
    };
    return width == null ? null : noteX - (width + _accidentalGap) * space;
  }

  List<double> get ledgerYs => note == null
      ? const []
      : [for (final line in Clef.ledgerSteps(step!)) yOf(line)];

  double get ledgerStart => noteX - _ledgerExtension * space;
  double get ledgerEnd => noteX + (noteheadWidth + _ledgerExtension) * space;

  bool get stemUp => Clef.stemUp(step ?? Clef.middleLineStep);

  /// The stem, from the notehead to its tip.
  (Offset, Offset)? get stem {
    if (note == null) return null;
    final inset = stemThickness * space / 2;
    final x = stemUp ? noteX + noteheadWidth * space - inset : noteX + inset;
    final y = noteY!;
    final middle = yOf(Clef.middleLineStep);
    // Notes far from the staff get longer stems that reach the middle line.
    final from = y + (stemUp ? -1 : 1) * _stemAttach * space;
    final regular = y + (stemUp ? -1 : 1) * _stemLength * space;
    final tip = stemUp
        ? (regular < middle ? regular : middle)
        : (regular > middle ? regular : middle);
    return (Offset(x, from), Offset(x, tip));
  }
}
