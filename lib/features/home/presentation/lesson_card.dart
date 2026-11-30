import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/app/theme/app_motion.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/note_reading/presentation/reading_labels.dart';
import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/unit_labels.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

String _summary(AppLocalizations l10n, UnitId unit) => switch (unit) {
  UnitId.treble => l10n.readingSummary(ReadingContent.treble),
  UnitId.bass => l10n.readingSummary(ReadingContent.bass),
  UnitId.accidentals => l10n.readingSummary(ReadingContent.accidentals),
  UnitId.intervals => l10n.intervalsSummary,
  UnitId.chords => l10n.chordsSummary,
};

/// One step of the lesson path. Each state has its own icon and text, so none
/// relies on color alone.
class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.unit,
    required this.status,
    required this.rounds,
    required this.onTap,
  });

  final UnitId unit;
  final LessonStatus status;

  /// Passing rounds; null when the progress is unknown.
  final int? rounds;

  /// Ignored while locked.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final locked = status == LessonStatus.locked;
    final current = status == LessonStatus.current;

    final String? detail;
    if (locked) {
      final required = LessonPath.requiredFor(unit)!;
      detail = l10n.lessonLocked(l10n.unitName(required));
    } else if (rounds case final rounds?) {
      detail = l10n.unitStatus(rounds);
    } else {
      detail = null;
    }

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: !locked,
        child: Card(
          shape: current
              ? RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  side: const BorderSide(color: AppColors.accent, width: 2),
                )
              : null,
          child: InkWell(
            onTap: locked ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  _StatusBadge(status),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (current)
                          Text(
                            l10n.lessonCurrent,
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                        Text(
                          l10n.unitName(unit),
                          style: textTheme.titleSmall?.copyWith(
                            color: locked ? AppColors.textSecondary : null,
                          ),
                        ),
                        Text(_summary(l10n, unit), style: textTheme.bodySmall),
                        if (detail != null)
                          Text(
                            detail,
                            style: textTheme.labelMedium?.copyWith(
                              color: switch (status) {
                                LessonStatus.completed => AppColors.success,
                                LessonStatus.locked => AppColors.textSecondary,
                                _ => AppColors.accent,
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!locked)
                    const Icon(Icons.chevron_right, color: AppColors.accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The lesson's state as a colored circle with an icon. A change made while
/// another screen covers Home is held back, so the unlock is seen on return.
class _StatusBadge extends StatefulWidget {
  const _StatusBadge(this.status);

  final LessonStatus status;

  @override
  State<_StatusBadge> createState() => _StatusBadgeState();
}

class _StatusBadgeState extends State<_StatusBadge> {
  late LessonStatus _shown = widget.status;

  @override
  Widget build(BuildContext context) {
    // Off while this screen can't be seen.
    if (TickerMode.valuesOf(context).enabled) _shown = widget.status;

    final (icon, circle, iconColor) = switch (_shown) {
      LessonStatus.completed => (
        Icons.check,
        AppColors.success,
        AppColors.background,
      ),
      LessonStatus.current => (
        Icons.play_arrow,
        AppColors.accent,
        AppColors.onAccent,
      ),
      LessonStatus.open => (
        Icons.music_note,
        AppColors.primaryAction,
        AppColors.textPrimary,
      ),
      LessonStatus.locked => (
        Icons.lock_outline,
        AppColors.outlineSubtle,
        AppColors.textSecondary,
      ),
    };

    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.slow),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: DecoratedBox(
        key: ValueKey(_shown),
        decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
        child: SizedBox.square(
          dimension: AppSizes.minTouchTarget,
          child: Icon(icon, color: iconColor),
        ),
      ),
    );
  }
}
