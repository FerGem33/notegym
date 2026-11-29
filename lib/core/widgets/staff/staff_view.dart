import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/staff/staff_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A staff panel with a clef and, optionally, one note.
class StaffView extends StatelessWidget {
  const StaffView({
    super.key,
    required this.clef,
    this.note,
    this.noteColor = AppColors.accent,
    this.height = 192,
    this.semanticLabel,
  });

  final Clef clef;

  /// Must satisfy [Clef.canDraw].
  final Pitch? note;
  final Color noteColor;
  final double height;

  /// Replaces the default description. The default never names the note, so a
  /// question doesn't give away its answer.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final description = switch ((clef, note)) {
      (Clef.treble, null) => l10n.staffTrebleEmpty,
      (Clef.treble, _) => l10n.staffTrebleNote,
      (Clef.bass, null) => l10n.staffBassEmpty,
      (Clef.bass, _) => l10n.staffBassNote,
    };
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel ?? description,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.outlineSubtle),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: StaffPainter(clef: clef, note: note, noteColor: noteColor),
          ),
        ),
      ),
    );
  }
}

class StaffPainter extends CustomPainter {
  const StaffPainter({
    required this.clef,
    required this.note,
    required this.noteColor,
  });

  static const fontFamily = 'Bravura';

  // SMuFL code points.
  static const _gClef = '\u{E050}';
  static const _fClef = '\u{E062}';
  static const _noteheadBlack = '\u{E0A4}';
  static const _flat = '\u{E260}';
  static const _sharp = '\u{E262}';

  final Clef clef;
  final Pitch? note;
  final Color noteColor;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = StaffLayout(size: size, clef: clef, note: note);
    final space = layout.space;

    Paint stroke(Color color, double thickness) => Paint()
      ..color = color
      ..strokeWidth = thickness * space;

    final staffPaint = stroke(
      AppColors.staffLine,
      StaffLayout.staffLineThickness,
    );
    for (final y in layout.lineYs) {
      canvas.drawLine(
        Offset(layout.lineStart, y),
        Offset(layout.lineEnd, y),
        staffPaint,
      );
    }

    _glyph(
      canvas,
      clef == Clef.treble ? _gClef : _fClef,
      Offset(layout.clefX, layout.clefBaseline),
      space,
      AppColors.staffLine,
    );

    if (note == null) return;

    final ledgerPaint = stroke(
      AppColors.staffLine,
      StaffLayout.ledgerLineThickness,
    );
    for (final y in layout.ledgerYs) {
      canvas.drawLine(
        Offset(layout.ledgerStart, y),
        Offset(layout.ledgerEnd, y),
        ledgerPaint,
      );
    }

    final noteY = layout.noteY!;
    if (layout.accidentalX case final x?) {
      _glyph(
        canvas,
        note!.accidental == Accidental.sharp ? _sharp : _flat,
        Offset(x, noteY),
        space,
        noteColor,
      );
    }
    _glyph(
      canvas,
      _noteheadBlack,
      Offset(layout.noteX, noteY),
      space,
      noteColor,
    );
    final (from, tip) = layout.stem!;
    canvas.drawLine(from, tip, stroke(noteColor, StaffLayout.stemThickness));
  }

  /// Draws a music symbol with its baseline origin at [origin].
  void _glyph(
    Canvas canvas,
    String glyph,
    Offset origin,
    double space,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: glyph,
        // In SMuFL fonts one em is four staff spaces. TextPainter ignores the
        // system text scale, which must not move notes.
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: space * 4,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter.paint(canvas, origin.translate(0, -baseline));
    painter.dispose();
  }

  @override
  bool shouldRepaint(StaffPainter oldDelegate) =>
      oldDelegate.clef != clef ||
      oldDelegate.note != note ||
      oldDelegate.noteColor != noteColor;
}
