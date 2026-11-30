import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/core/widgets/staff/melody_staff_layout.dart';
import 'package:final_proyect/core/widgets/staff/staff_layout.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:material_ui/material_ui.dart';

/// Draws one line of a melody.
///
/// The [marked] note is amber inside a framed band with a pointer above it, so
/// it doesn't rely on color. Notes before it are dimmed.
class MelodyStaffLineView extends StatelessWidget {
  const MelodyStaffLineView({
    super.key,
    required this.layout,
    required this.line,
    required this.marked,
    required this.semanticLabel,
  });

  final MelodyStaffLayout layout;
  final int line;

  /// The melody index of the current note; the melody's length once all are
  /// done.
  final int marked;

  /// Must not name the notes, so reading stays the exercise.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: semanticLabel,
    child: SizedBox(
      width: layout.width,
      height: layout.height,
      child: CustomPaint(
        painter: MelodyStaffPainter(layout: layout, line: line, marked: marked),
      ),
    ),
  );
}

class MelodyStaffPainter extends CustomPainter {
  const MelodyStaffPainter({
    required this.layout,
    required this.line,
    required this.marked,
  });

  // SMuFL code points.
  static const _gClef = '\u{E050}';
  static const _timeFour = '\u{E084}';
  static const _noteheadHalf = '\u{E0A3}';
  static const _noteheadBlack = '\u{E0A4}';
  static const _flagUp = '\u{E240}';
  static const _flagDown = '\u{E241}';
  static const _dot = '\u{E1E7}';

  final MelodyStaffLayout layout;
  final int line;
  final int marked;

  @override
  void paint(Canvas canvas, Size size) {
    final space = layout.space;
    final content = layout.lines[line];

    Paint stroke(Color color, double thickness) => Paint()
      ..color = color
      ..strokeWidth = thickness * space;

    // First, so the staff and notes draw over it.
    for (final note in content.notes) {
      if (note.index == marked) _marker(canvas, note);
    }

    final staffPaint = stroke(
      AppColors.staffLine,
      StaffLayout.staffLineThickness,
    );
    final lineYs = layout.staffLineYs;
    final end = content.barLineXs.last;
    for (final y in lineYs) {
      canvas.drawLine(Offset(layout.lineStart, y), Offset(end, y), staffPaint);
    }

    _glyph(
      canvas,
      _gClef,
      Offset(layout.clefX, layout.clefBaseline),
      AppColors.staffLine,
    );
    if (content.timeSignatureX case final x?) {
      // Each digit is centered on its baseline, in one half of the staff.
      for (final step in [6, 2]) {
        _glyph(
          canvas,
          _timeFour,
          Offset(x, layout.yOf(step)),
          AppColors.staffLine,
        );
      }
    }

    final top = lineYs.last;
    final bottom = lineYs.first;
    void barLine(double x, double thickness) => canvas.drawLine(
      Offset(x - thickness * space / 2, top),
      Offset(x - thickness * space / 2, bottom),
      stroke(AppColors.staffLine, thickness),
    );
    for (final x in content.barLineXs) {
      final isEnd = content.endsMelody && x == end;
      barLine(x, isEnd ? 0.5 : StaffLayout.staffLineThickness);
      if (isEnd) barLine(x - 0.85 * space, StaffLayout.staffLineThickness);
    }

    for (final note in content.notes) {
      final color = _colorOf(note.index);
      for (final y in note.ledgerYs) {
        canvas.drawLine(
          Offset(note.x - 0.35 * space, y),
          Offset(note.x + (StaffLayout.noteheadWidth + 0.35) * space, y),
          stroke(AppColors.staffLine, StaffLayout.ledgerLineThickness),
        );
      }
      _glyph(
        canvas,
        note.value.hasOpenHead ? _noteheadHalf : _noteheadBlack,
        Offset(note.x, note.y),
        color,
      );
      canvas.drawLine(
        note.stemFrom,
        note.stemTip,
        stroke(color, StaffLayout.stemThickness),
      );
      if (note.hasFlag) {
        _glyph(
          canvas,
          note.stemUp ? _flagUp : _flagDown,
          note.stemTip.translate(-StaffLayout.stemThickness * space / 2, 0),
          color,
        );
      }
      if (note.value.isDotted) {
        // A dot never sits on a line.
        _glyph(
          canvas,
          _dot,
          Offset(
            note.x + (StaffLayout.noteheadWidth + 0.35) * space,
            layout.yOf(note.step.isEven ? note.step + 1 : note.step),
          ),
          color,
        );
      }
    }

    // A beam takes the color of the first of its notes still to be played.
    for (final beam in content.beams) {
      final under = content.notes.where(
        (note) =>
            note.beamed &&
            note.stemTip.dx >= beam.left &&
            note.stemTip.dx <= beam.right,
      );
      final pending = under.where((note) => note.index >= marked);
      canvas.drawRect(
        beam,
        Paint()..color = _colorOf((pending.firstOrNull ?? under.last).index),
      );
    }
  }

  Color _colorOf(int index) => index < marked
      ? AppColors.textSecondary
      : index == marked
      ? AppColors.accent
      : AppColors.staffLine;

  void _marker(Canvas canvas, PlacedNote note) {
    final space = layout.space;
    final center = note.x + StaffLayout.noteheadWidth * space / 2;
    final band = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        center - 1.2 * space,
        space * 1.1,
        center + 1.2 * space,
        layout.height - 1,
      ),
      Radius.circular(space * 0.6),
    );
    canvas
      ..drawRRect(
        band,
        Paint()..color = AppColors.accent.withValues(alpha: 0.16),
      )
      ..drawRRect(
        band,
        Paint()
          ..color = AppColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawPath(
        Path()
          ..moveTo(center - 0.7 * space, 0)
          ..lineTo(center + 0.7 * space, 0)
          ..lineTo(center, 0.9 * space)
          ..close(),
        Paint()..color = AppColors.accent,
      );
  }

  /// Draws a music symbol with its baseline origin at [origin].
  void _glyph(Canvas canvas, String glyph, Offset origin, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: glyph,
        // One em is four staff spaces. TextPainter ignores the system text
        // scale, which must not move notes.
        style: TextStyle(
          fontFamily: StaffPainter.fontFamily,
          fontSize: layout.space * 4,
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
  bool shouldRepaint(MelodyStaffPainter old) =>
      old.layout.width != layout.width ||
      old.layout.space != layout.space ||
      old.layout.barsPerLine != layout.barsPerLine ||
      old.layout.melody != layout.melody ||
      old.line != line ||
      old.marked != marked;
}
