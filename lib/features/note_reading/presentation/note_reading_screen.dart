import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/note_reading/domain/note_round.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/note_reading/presentation/reading_labels.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_summary_card.dart';
import 'package:final_proyect/features/progress/presentation/unit_labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Chooses what a note reading round practices.
class NoteReadingScreen extends ConsumerWidget {
  const NoteReadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    // Starts loading the sounds before a round needs them.
    ref.watch(pianoPlayerProvider);
    final progress = ref.watch(userProgressProvider).value?.unitProgress;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.noteReadingTitle)),
      body: ScreenBody(
        children: [
          const ProgressSummaryCard(),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.readingChoose, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.readingRules(
              NoteRound.length.inSeconds,
              Scoring.passingPercent,
              Scoring.passingAnswers,
            ),
            style: textTheme.bodySmall,
          ),
          for (final content in ReadingContent.values) ...[
            const SizedBox(height: AppSpacing.md),
            _ContentCard(
              content: content,
              // Unknown until the profile loads; playing doesn't need it.
              rounds: progress == null ? null : progress[content.unit] ?? 0,
            ),
          ],
        ],
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.content, required this.rounds});

  final ReadingContent content;
  final int? rounds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final completed = (rounds ?? 0) >= UnitId.roundsToComplete;

    return MergeSemantics(
      child: Card(
        child: InkWell(
          onTap: () => context.push(Routes.noteRound(content.name)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(
                  completed ? Icons.check_circle : Icons.music_note,
                  color: completed ? AppColors.success : AppColors.primary,
                  size: 32,
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.readingTitle(content),
                        style: textTheme.titleSmall,
                      ),
                      Text(
                        l10n.readingSummary(content),
                        style: textTheme.bodySmall,
                      ),
                      if (rounds != null)
                        Text(
                          l10n.unitStatus(rounds!),
                          style: textTheme.labelMedium?.copyWith(
                            color: completed
                                ? AppColors.success
                                : AppColors.accent,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.play_arrow, color: AppColors.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
