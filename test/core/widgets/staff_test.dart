import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/staff/staff_layout.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/localized_host.dart';

const _size = Size(320, 192);

StaffLayout _layout(Clef clef, String code) =>
    StaffLayout(size: _size, clef: clef, note: Pitch.parse(code));

void main() {
  test('five evenly spaced lines', () {
    final layout = StaffLayout(size: _size, clef: Clef.treble);
    expect(layout.space, 16);
    expect(layout.lineYs, [128, 112, 96, 80, 64]);
    expect(layout.noteY, isNull);
    expect(layout.stem, isNull);
    expect(layout.ledgerYs, isEmpty);
  });

  test('lines and spaces', () {
    // G4 sits on the second line from the bottom; A4 in the space above.
    expect(_layout(Clef.treble, 'G4').noteY, 112);
    expect(_layout(Clef.treble, 'A4').noteY, 104);
    // C4 has its own ledger line, through its center.
    final middleC = _layout(Clef.treble, 'C4');
    expect(middleC.noteY, 144);
    expect(middleC.ledgerYs, [144]);
    expect(_layout(Clef.bass, 'C4').ledgerYs, [48]);
  });

  test('every drawable note and its stem stay inside the view', () {
    for (final clef in Clef.values) {
      for (var midi = 36; midi <= 84; midi++) {
        for (final flats in [false, true]) {
          final pitch = Pitch.fromMidi(midi, preferFlats: flats);
          if (!clef.canDraw(pitch)) continue;
          final layout = StaffLayout(size: _size, clef: clef, note: pitch);
          final reason = '${clef.name} ${pitch.code}';
          final (from, tip) = layout.stem!;

          // Notehead, including half a space above and below.
          expect(layout.noteY! - 8, greaterThanOrEqualTo(0), reason: reason);
          expect(layout.noteY! + 8, lessThanOrEqualTo(192), reason: reason);
          for (final y in [from.dy, tip.dy]) {
            expect(y, inInclusiveRange(0, 192), reason: reason);
          }
          expect(layout.ledgerEnd, lessThan(layout.lineEnd), reason: reason);
        }
      }
    }
  });

  test('stems: side, direction and length', () {
    final up = _layout(Clef.treble, 'A4');
    final (upFrom, upTip) = up.stem!;
    expect(upTip.dy, lessThan(upFrom.dy));
    expect(upFrom.dx, greaterThan(up.noteX + up.space));
    expect(up.noteY! - upTip.dy, 3.5 * 16);

    final down = _layout(Clef.treble, 'B4');
    final (downFrom, downTip) = down.stem!;
    expect(downTip.dy, greaterThan(downFrom.dy));
    expect(downFrom.dx, lessThan(down.noteX + down.space / 4));

    // A far note's stem reaches the middle line.
    final far = _layout(Clef.bass, 'C2');
    expect(far.stem!.$2.dy, far.yOf(Clef.middleLineStep));
  });

  test('accidentals sit left of the note, clear of ledger lines', () {
    expect(_layout(Clef.treble, 'F4').accidentalX, isNull);
    for (final (code, width) in [
      ('Cs4', StaffLayout.sharpWidth),
      ('Db4', StaffLayout.flatWidth),
    ]) {
      final layout = _layout(Clef.treble, code);
      final right = layout.accidentalX! + width * layout.space;
      expect(right, lessThan(layout.noteX), reason: code);
      expect(right, lessThan(layout.ledgerStart), reason: code);
      expect(
        layout.accidentalX,
        greaterThan(layout.clefX + StaffLayout.clefWidth * layout.space),
        reason: code,
      );
    }
  });

  test('fits a narrow phone', () {
    final layout = StaffLayout(
      size: const Size(270, 192),
      clef: Clef.bass,
      note: Pitch.parse('Cs3'),
    );
    expect(
      layout.accidentalX,
      greaterThan(layout.clefX + StaffLayout.clefWidth * layout.space),
    );
  });

  testWidgets('describes itself without naming the note', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (language, expected) in [
      ('en', 'Bass clef staff with one note'),
      ('es', 'Pentagrama en clave de fa con una nota'),
    ]) {
      await tester.pumpWidget(
        localizedHost(
          StaffView(clef: Clef.bass, note: Pitch.parse('E3')),
          language: language,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byType(StaffView)),
        isSemantics(label: expected, isImage: true),
      );
    }
    await tester.pumpWidget(localizedHost(const StaffView(clef: Clef.treble)));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Empty treble clef staff'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
