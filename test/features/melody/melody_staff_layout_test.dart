import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/staff/melody_staff_layout.dart';
import 'package:final_proyect/core/widgets/staff/staff_layout.dart';
import 'package:final_proyect/features/melody/domain/melody_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

final _piece = MelodyCatalog.odeToJoy;

MelodyStaffLayout _layout({
  double width = 336,
  double space = 11,
  int barsPerLine = 2,
}) => MelodyStaffLayout(
  melody: _piece,
  width: width,
  space: space,
  barsPerLine: barsPerLine,
);

/// The sizes the screen uses: narrow phone, test phone and two in landscape.
const _sizes = [
  (width: 288.0, space: 9.6, bars: 2),
  (width: 352.0, space: 11.7, bars: 2),
  (width: 708.0, space: 10.0, bars: 4),
  (width: 798.0, space: 10.0, bars: 4),
];

void main() {
  test('splits the bars into lines and keeps every note in order', () {
    for (final (bars, count) in [(2, 8), (4, 4)]) {
      final layout = _layout(width: 700, barsPerLine: bars);
      expect(layout.lines, hasLength(count));
      expect([
        for (final line in layout.lines) ...line.notes.map((n) => n.index),
      ], List.generate(_piece.notes.length, (i) => i));
      for (final line in layout.lines) {
        expect(line.barLineXs, hasLength(bars));
      }
      // Only the first line has the time signature, and the last one ends.
      expect(layout.lines.map((line) => line.timeSignatureX != null), [
        true,
        ...List.filled(count - 1, false),
      ]);
      expect(layout.lines.map((line) => line.endsMelody), [
        ...List.filled(count - 1, false),
        true,
      ]);
    }
  });

  test('finds the line of a note, also once all are done', () {
    final layout = _layout();
    expect(layout.lineOf(0), 0);
    for (final (number, line) in layout.lines.indexed) {
      expect(layout.lineOf(line.notes.first.index), number);
      expect(layout.lineOf(line.notes.last.index), number);
    }
    expect(layout.lineOf(_piece.notes.length), layout.lines.length - 1);
  });

  test('notes fit their line and never touch each other', () {
    for (final size in _sizes) {
      final layout = _layout(
        width: size.width,
        space: size.space,
        barsPerLine: size.bars,
      );
      final head = StaffLayout.noteheadWidth * size.space;
      for (final line in layout.lines) {
        for (final (i, note) in line.notes.indexed) {
          final reason = '$size note ${note.index}';
          final next = i + 1 < line.notes.length ? line.notes[i + 1] : null;
          if (next != null) {
            expect(next.x, greaterThan(note.x + head), reason: reason);
          }
          // Left of the bar line that closes its bar.
          final barEnd = line.barLineXs.firstWhere((x) => x > note.x);
          expect(note.x + head, lessThan(barEnd), reason: reason);
          expect(barEnd, lessThanOrEqualTo(layout.width), reason: reason);
          for (final y in [note.y, note.stemTip.dy, note.stemFrom.dy]) {
            expect(y, inInclusiveRange(0, layout.height), reason: reason);
          }
          expect(
            note.y + size.space / 2,
            lessThanOrEqualTo(layout.height),
            reason: reason,
          );
        }
      }
    }
  });

  test('lines, spaces and ledger lines', () {
    final layout = _layout();
    final notes = [for (final line in layout.lines) ...line.notes];
    for (final (index, note) in _piece.notes.indexed) {
      final placed = notes[index];
      expect(placed.y, layout.yOf(MelodyStaffLayout.clef.stepOf(note.pitch)));
      final ledgers = switch (note.pitch.code) {
        'C4' => 1,
        'G3' => 2,
        _ => 0,
      };
      expect(placed.ledgerYs, hasLength(ledgers), reason: note.pitch.code);
    }
    // Room for the low G, below what the one-note staff draws.
    expect(MelodyStaffLayout.clef.canDraw(Pitch.parse('G3')), isFalse);
    expect(layout.bottomStep, lessThan(-5));
  });

  test('flags and beams', () {
    final layout = _layout();
    final notes = [for (final line in layout.lines) ...line.notes];
    final eighths = notes.where((n) => n.value == NoteValue.eighth);

    // Three single eighths after dotted quarters, and two beamed pairs.
    expect(eighths.where((n) => n.hasFlag), hasLength(3));
    expect(eighths.where((n) => n.beamed), hasLength(4));
    expect(
      notes.where((n) => n.beamed && n.value != NoteValue.eighth),
      isEmpty,
    );
    expect(notes.where((n) => n.value.isDotted), hasLength(3));

    final beams = [for (final line in layout.lines) ...line.beams];
    expect(beams, hasLength(2));
    for (final beam in beams) {
      final joined = notes
          .where((n) => n.beamed && beam.inflate(1).contains(n.stemTip))
          .toList();
      expect(joined.length, greaterThanOrEqualTo(2));
    }
    // A beamed pair shares one stem height.
    final pair = eighths.where((n) => n.beamed).take(2).toList();
    expect(pair[0].stemTip.dy, pair[1].stemTip.dy);
    expect(pair[0].stemUp, pair[1].stemUp);
  });
}
