import 'dart:math';

import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/app/theme/app_motion.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';

enum AnswerMark {
  /// Waiting for an answer.
  none,

  /// The right answer, after answering.
  correct,

  /// The chosen answer, when it was wrong.
  wrong,

  /// Not involved in the result.
  faded,
}

/// How to show [option]. [expected] and [chosen] are null until answered.
AnswerMark answerMarkFor<T extends Object>(
  T option, {
  required T? expected,
  required T? chosen,
}) {
  if (expected == null) return AnswerMark.none;
  if (option == expected) return AnswerMark.correct;
  if (option == chosen) return AnswerMark.wrong;
  return AnswerMark.faded;
}

/// One choice in a multiple-choice question. The result is shown with an icon
/// and announced in words, not only with color.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.label,
    required this.onPressed,
    this.mark = AnswerMark.none,
  });

  final String label;

  /// Null once the question is answered.
  final VoidCallback? onPressed;
  final AnswerMark mark;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (color, icon, spoken) = switch (mark) {
      AnswerMark.none => (AppColors.outline, null, null),
      AnswerMark.correct => (
        AppColors.success,
        Icons.check_circle,
        l10n.optionCorrect,
      ),
      AnswerMark.wrong => (AppColors.error, Icons.cancel, l10n.optionWrong),
      AnswerMark.faded => (AppColors.outlineSubtle, null, null),
    };
    final marked = icon != null;

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: spoken == null ? label : '$label, $spoken',
      onTap: onPressed,
      excludeSemantics: true,
      child: _AnswerMotion(
        mark: mark,
        child: Material(
          animationDuration: AppMotion.of(context, AppMotion.standard),
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
            side: BorderSide(color: color, width: marked ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.buttonHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (marked) ...[
                      Icon(icon, color: color, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: mark == AnswerMark.faded
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves an option when it's marked: a wrong choice shakes and the right
/// answer pulses. The icon and border say the same without motion.
class _AnswerMotion extends StatelessWidget {
  const _AnswerMotion({required this.mark, required this.child});

  final AnswerMark mark;
  final Widget child;

  static const _shake = 6.0;
  static const _pulse = 0.04;

  @override
  Widget build(BuildContext context) {
    final moves = mark == AnswerMark.correct || mark == AnswerMark.wrong;
    return TweenAnimationBuilder<double>(
      // Runs from 0 to 1 once, when the mark appears. Both effects start and
      // end at rest.
      tween: Tween(end: moves ? 1 : 0),
      duration: moves ? AppMotion.of(context, AppMotion.slow) : Duration.zero,
      child: child,
      builder: (context, t, child) {
        final wave = moves ? sin(t * pi) : 0.0;
        return Transform.translate(
          offset: Offset(
            mark == AnswerMark.wrong ? _shake * sin(t * pi * 4) : 0,
            0,
          ),
          child: Transform.scale(
            scale: mark == AnswerMark.correct ? 1 + _pulse * wave : 1,
            child: child,
          ),
        );
      },
    );
  }
}

/// Lays options out in equal columns: two on phones, four on wide screens,
/// one if large text would not fit two.
class AnswerGrid extends StatelessWidget {
  const AnswerGrid({super.key, required this.children});

  final List<Widget> children;

  static const _minColumnWidth = 116.0;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, constraints) {
        final fits =
            constraints.maxWidth ~/ (_minColumnWidth * textScale.clamp(1, 2));
        final columns = fits >= 4
            ? 4
            : fits >= 2
            ? 2
            : 1;
        final width =
            (constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
