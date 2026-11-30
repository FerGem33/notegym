import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/section_title.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/profile/domain/practice_stats.dart';
import 'package:final_proyect/features/profile/presentation/stats_providers.dart';
import 'package:final_proyect/features/profile/presentation/widgets/skill_labels.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Accuracy per exercise and the weak spots.
class StatsSection extends ConsumerStatefulWidget {
  const StatsSection({super.key});

  @override
  ConsumerState<StatsSection> createState() => _StatsSectionState();
}

class _StatsSectionState extends ConsumerState<StatsSection> {
  bool _visible = true;

  /// The tab stays alive while another one is shown, so the stats are read
  /// again each time it returns.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.invalidate(skillStatsProvider);
      });
    }
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stats = ref.watch(skillStatsProvider);

    // While reading again, what was read before stays on screen.
    if (stats.isLoading && !stats.hasValue) return const LoadingView();
    if (stats.hasError && !stats.isLoading) {
      return ErrorView(
        title: l10n.statsErrorTitle,
        message: l10n.connectionRetryMessage,
        onRetry: () => ref.invalidate(skillStatsProvider),
      );
    }
    final all = stats.value;
    if (all == null) return const LoadingView();
    final summary = PracticeStats.from(all);
    if (!summary.hasAnswers) {
      return EmptyView(
        title: l10n.statsEmptyTitle,
        message: l10n.statsEmptyMessage,
        icon: Icons.insights_outlined,
      );
    }
    return _Stats(summary: summary, stats: all);
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.summary, required this.stats});

  final PracticeStats summary;
  final List<SkillStat> stats;

  static String _kindName(AppLocalizations l10n, SkillKind kind) =>
      switch (kind) {
        SkillKind.reading => l10n.noteReadingTitle,
        SkillKind.intervals => l10n.intervalsTitle,
        SkillKind.chords => l10n.chordsTitle,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondary,
    );
    const gap = SizedBox(height: AppSpacing.md);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.statsPracticeTitle),
        gap,
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, kind) in SkillKind.values.indexed) ...[
                  if (index > 0) gap,
                  _KindAccuracy(
                    name: _kindName(l10n, kind),
                    totals: summary.totals[kind]!,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionTitle(l10n.weakSpotsTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.weakSpotsRule(weakSpotMinAttempts, Scoring.passingPercent),
          style: secondary,
        ),
        gap,
        if (summary.weakSpots.isEmpty)
          Text(
            PracticeStats.canJudge(stats)
                ? l10n.weakSpotsNone
                : l10n.weakSpotsNotEnough,
          )
        else
          Card(
            child: Column(
              children: [
                for (final (index, spot) in summary.weakSpots.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  _WeakSpotRow(spot: spot),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _KindAccuracy extends StatelessWidget {
  const _KindAccuracy({required this.name, required this.totals});

  final String name;
  final AnswerTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: textTheme.titleSmall),
          Text(
            totals.attempts == 0
                ? l10n.statsNoAnswers
                : l10n.statsAnswers(
                    totals.correct,
                    totals.attempts,
                    totals.accuracyPercent,
                  ),
            style: textTheme.bodyMedium,
          ),
          if (totals.attempts > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            // The line above already says this to screen readers.
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: totals.correct / totals.attempts,
                minHeight: 8,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WeakSpotRow extends StatelessWidget {
  const _WeakSpotRow({required this.spot});

  final WeakSpot spot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final stat = spot.stat;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.flag_outlined, color: AppColors.accent),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.skillName(stat.skillId),
                    style: textTheme.titleSmall,
                  ),
                  Text(
                    l10n.statsAnswers(
                      stat.correct,
                      stat.attempts,
                      spot.accuracyPercent,
                    ),
                    style: textTheme.bodyMedium,
                  ),
                  if (spot.confusedWith case final answer?)
                    Text(
                      l10n.weakSpotConfused(
                        l10n.answerName(stat.skillId, answer),
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
