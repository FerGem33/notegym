import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/intervals/domain/interval_level.dart';
import 'package:final_proyect/features/intervals/domain/interval_round.dart';
import 'package:final_proyect/features/intervals/presentation/interval_labels.dart';
import 'package:final_proyect/features/intervals/presentation/interval_providers.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/progress_summary_card.dart';
import 'package:final_proyect/features/progress/presentation/unit_labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the current level of interval training and starts a round.
class IntervalsScreen extends ConsumerWidget {
  const IntervalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    // Starts loading the sounds before a round needs them.
    ref.watch(pianoPlayerProvider);
    final rounds = ref.watch(intervalRoundsProvider);
    final level = rounds == null
        ? null
        : IntervalLevel.forPassingRounds(rounds);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.intervalsTitle)),
      body: ScreenBody(
        children: [
          const ProgressSummaryCard(),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.intervalsRules(IntervalRound.length, Scoring.passingPercent),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (level != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.intervalsLevel(
                        level.number,
                        IntervalLevel.values.length,
                      ),
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      l10n.unitStatus(rounds!),
                      style: textTheme.labelMedium?.copyWith(
                        color: rounds >= UnitId.roundsToComplete
                            ? AppColors.success
                            : AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      // Non-breaking spaces keep each name on one line.
                      level.intervals
                          .map(l10n.intervalName)
                          .map((name) => name.replaceAll(' ', '\u00a0'))
                          .join(' · '),
                      style: textTheme.bodyMedium,
                    ),
                    if (level != IntervalLevel.values.last) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(l10n.intervalsMore, style: textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: l10n.startRound,
            // Waits only for the saved level, which decides the questions.
            isLoading: level == null,
            onPressed: () => context.push(Routes.intervalRound),
          ),
        ],
      ),
    );
  }
}
