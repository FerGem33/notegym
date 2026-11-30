import 'dart:math';
import 'dart:ui';

import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/staff/staff_layout.dart';

/// Where one note of a melody goes, within its line.
class PlacedNote {
  PlacedNote({
    required this.index,
    required this.value,
    required this.step,
    required this.x,
    required this.y,
    required this.ledgerYs,
    required this.stemUp,
    required this.stemFrom,
    required this.stemTip,
    required this.beamed,
    required this.accidental,
    required this.accidentalX,
  });

  /// The position in the whole melody.
  final int index;
  final NoteValue value;
  final int step;

  /// The notehead's left edge and vertical center.
  final double x;
  final double y;
  final List<double> ledgerYs;
  final bool stemUp;
  final Offset stemFrom;
  final Offset stemTip;

  /// Joined to a neighbor by a beam, so it has no flag.
  final bool beamed;

  /// The sign written before the note and its left edge; null for none.
  final Accidental? accidental;
  final double? accidentalX;

  bool get hasFlag => value == NoteValue.eighth && !beamed;
}

/// One line of music: some whole bars.
class MelodyStaffLine {
  const MelodyStaffLine({
    required this.notes,
    required this.beams,
    required this.barLineXs,
    required this.keySignatureX,
    required this.timeSignatureX,
    required this.endsMelody,
  });

  final List<PlacedNote> notes;

  /// Each beam's area.
  final List<Rect> beams;

  /// The end of each bar.
  final List<double> barLineXs;

  /// Set on every line of a piece with a key signature.
  final double? keySignatureX;

  /// Set on the first line only.
  final double? timeSignatureX;
  final bool endsMelody;
}

/// Splits a melody into lines of treble staff and places everything on them.
/// Distances are in staff spaces: the gap between two staff lines. All lines
/// have the same height, which depends on the melody's range.
class MelodyStaffLayout {
  MelodyStaffLayout({
    required this.melody,
    required this.width,
    required this.space,
    required int maxBarsPerLine,
  }) {
    _measureHeight();
    barsPerLine = _fittingBarsPerLine(maxBarsPerLine);
    final signs = melody.writtenAccidentals;
    var index = 0;
    final lines = <MelodyStaffLine>[];
    for (var first = 0; first < melody.bars.length; first += barsPerLine) {
      final bars = melody.bars.sublist(
        first,
        min(first + barsPerLine, melody.bars.length),
      );
      lines.add(
        _line(
          bars,
          signs: signs,
          firstIndex: index,
          isFirst: first == 0,
          isLast: first + barsPerLine >= melody.bars.length,
        ),
      );
      index += bars.fold(0, (sum, bar) => sum + bar.length);
    }
    this.lines = List.unmodifiable(lines);
  }

  static const clef = Clef.treble;
  static const timeSignatureWidth = 1.8;
  static const beamThickness = 0.5;

  /// How far a ledger line reaches past its note: little enough that two
  /// neighbors' lines don't join.
  static const ledgerExtension = 0.3;
  static const _stemLength = 3.5;
  static const _stemAttach = 0.168;
  static const _gap = 0.5;
  static const keySharpWidth = 1.1;

  /// What a sign takes before its note, with the gap between them.
  static const accidentalRoom = 1.25;

  /// The least space between a notehead and whatever comes next.
  static const _clearance = 0.2;
  static const _barPadding = 0.6;

  /// Room above the highest mark for the pointer over the current note.
  static const _markerSteps = 3;

  final Melody melody;
  final double width;
  final double space;

  /// As many as asked for, or fewer if a bar's notes wouldn't fit.
  late final int barsPerLine;
  late final List<MelodyStaffLine> lines;

  /// The highest and lowest staff steps a line has room for.
  late final int topStep;
  late final int bottomStep;

  double get height => (topStep - bottomStep) * space / 2;

  /// The vertical center of a staff step.
  double yOf(int step) => (topStep - step) * space / 2;

  List<double> get staffLineYs => [
    for (var step = 0; step <= Clef.topLineStep; step += 2) yOf(step),
  ];

  double get lineStart => space * 0.25;
  double get lineEnd => width - space * 0.25;
  double get clefX => lineStart + space * _gap;
  double get clefBaseline => yOf(clef.anchorStep);

  /// The line that holds a note of the melody.
  int lineOf(int index) {
    final found = lines.indexWhere((line) => line.notes.last.index >= index);
    return found < 0 ? lines.length - 1 : found;
  }

  void _measureHeight() {
    var top = Clef.topLineStep + 2;
    var bottom = -1;
    for (final bar in melody.bars) {
      for (final group in _groups(bar)) {
        final steps = [for (final i in group) clef.stepOf(bar[i].pitch)];
        // A beamed note can point the other way than it would alone.
        final up = _groupStemUp(steps);
        for (final step in steps) {
          // Stems are 7 steps long, and reach at least the middle line.
          final tip = up
              ? max(step + 7, Clef.middleLineStep)
              : min(step - 7, Clef.middleLineStep);
          top = [top, step + 1, tip].reduce(max);
          bottom = [bottom, step - 2, tip].reduce(min);
        }
      }
    }
    topStep = top + _markerSteps;
    bottomStep = bottom - 1;
  }

  /// Longer notes get more room, though not in full proportion, so that short
  /// ones don't collide.
  static double _room(NoteValue value) => switch (value) {
    NoteValue.eighth => 1.5,
    NoteValue.quarter => 2,
    NoteValue.dottedQuarter => 2.6,
    NoteValue.half => 2.8,
    NoteValue.dottedHalf => 3.2,
  };

  double get _afterClef => clefX + (StaffLayout.clefWidth + _gap) * space;

  double get _keyWidth => melody.keySignature.sharps.isEmpty
      ? 0
      : (melody.keySignature.sharps.length * keySharpWidth + _gap) * space;

  double _musicStart({required bool isFirst}) =>
      _afterClef +
      _keyWidth +
      (isFirst ? (timeSignatureWidth + _gap) * space : 0);

  /// Halves the bars on a line until the fullest bar fits. The first line has
  /// the least room, so it sets the width for all.
  int _fittingBarsPerLine(int most) {
    final signs = melody.writtenAccidentals;
    final room = lineEnd - _musicStart(isFirst: true);
    var count = most;
    while (count > 1) {
      var index = 0;
      var allFit = true;
      for (final bar in melody.bars) {
        final signCount = signs
            .sublist(index, index + bar.length)
            .nonNulls
            .length;
        index += bar.length;
        final free =
            room / count - (_barPadding + signCount * accidentalRoom) * space;
        final total = bar.fold(0.0, (sum, note) => sum + _room(note.value));
        final tightest = bar.map((note) => _room(note.value)).reduce(min);
        if (free * tightest / total <
            (StaffLayout.noteheadWidth + _clearance) * space) {
          allFit = false;
        }
      }
      if (allFit) break;
      count ~/= 2;
    }
    return count;
  }

  MelodyStaffLine _line(
    List<List<MelodyNote>> bars, {
    required List<Accidental?> signs,
    required int firstIndex,
    required bool isFirst,
    required bool isLast,
  }) {
    final musicStart = _musicStart(isFirst: isFirst);
    final barWidth = (lineEnd - musicStart) / barsPerLine;
    final padding = space * _barPadding;

    final notes = <PlacedNote>[];
    final beams = <Rect>[];
    final barLines = <double>[];
    var index = firstIndex;
    for (final (barNumber, bar) in bars.indexed) {
      final start = musicStart + barWidth * barNumber;
      final total = bar.fold(0.0, (sum, note) => sum + _room(note.value));
      final barSigns = signs.sublist(index, index + bar.length);
      // Signs get their own room; the rest is shared by duration.
      final free =
          barWidth -
          padding -
          barSigns.nonNulls.length * accidentalRoom * space;
      var used = 0.0;
      var signRoom = 0.0;
      final xs = <double>[];
      for (final (position, note) in bar.indexed) {
        if (barSigns[position] != null) signRoom += accidentalRoom * space;
        xs.add(start + padding + signRoom + free * used / total);
        used += _room(note.value);
      }
      for (final group in _groups(bar)) {
        _place(bar, barSigns, xs, group, index, notes, beams);
      }
      index += bar.length;
      barLines.add(start + barWidth);
    }

    return MelodyStaffLine(
      notes: notes,
      beams: beams,
      barLineXs: barLines,
      keySignatureX: _keyWidth > 0 ? _afterClef : null,
      timeSignatureX: isFirst ? _afterClef + _keyWidth : null,
      endsMelody: isLast,
    );
  }

  /// Splits a bar into runs of positions: eighths that start in the same beat
  /// go together, and every other note is alone.
  List<List<int>> _groups(List<MelodyNote> bar) {
    final groups = <List<int>>[];
    var start = 0;
    int? openBeat;
    for (final (position, note) in bar.indexed) {
      final beat = note.value == NoteValue.eighth
          ? start ~/ melody.eighthsPerBeam
          : null;
      if (beat != null && beat == openBeat) {
        groups.last.add(position);
      } else {
        groups.add([position]);
      }
      openBeat = beat;
      start += note.value.eighths;
    }
    return groups;
  }

  /// By the average position of the notes that share the stem direction.
  static bool _groupStemUp(List<int> steps) =>
      Clef.stemUp((steps.reduce((a, b) => a + b) / steps.length).round());

  void _place(
    List<MelodyNote> bar,
    List<Accidental?> signs,
    List<double> xs,
    List<int> group,
    int barStartIndex,
    List<PlacedNote> notes,
    List<Rect> beams,
  ) {
    final steps = [for (final i in group) clef.stepOf(bar[i].pitch)];
    final beamed = group.length > 1;
    // A beamed group shares one direction and one beam height.
    final up = _groupStemUp(steps);
    final direction = up ? -1 : 1;
    final middle = yOf(Clef.middleLineStep);
    double tipFor(int step) {
      final regular = yOf(step) + direction * _stemLength * space;
      return up ? min(regular, middle) : max(regular, middle);
    }

    final tips = [for (final step in steps) tipFor(step)];
    final shared = tips.reduce(up ? min : max);
    final stemInset = StaffLayout.stemThickness * space / 2;
    double stemX(double x) =>
        up ? x + StaffLayout.noteheadWidth * space - stemInset : x + stemInset;

    for (final (n, i) in group.indexed) {
      final y = yOf(steps[n]);
      notes.add(
        PlacedNote(
          index: barStartIndex + i,
          value: bar[i].value,
          step: steps[n],
          x: xs[i],
          y: y,
          ledgerYs: [for (final line in Clef.ledgerSteps(steps[n])) yOf(line)],
          stemUp: up,
          stemFrom: Offset(stemX(xs[i]), y + direction * _stemAttach * space),
          stemTip: Offset(stemX(xs[i]), beamed ? shared : tips[n]),
          beamed: beamed,
          accidental: signs[i],
          accidentalX: signs[i] == null ? null : xs[i] - accidentalRoom * space,
        ),
      );
    }
    if (beamed) {
      final thickness = beamThickness * space;
      beams.add(
        Rect.fromLTRB(
          stemX(xs[group.first]) - stemInset,
          up ? shared : shared - thickness,
          stemX(xs[group.last]) + stemInset,
          up ? shared + thickness : shared,
        ),
      );
    }
  }
}
