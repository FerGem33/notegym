import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/features/home/domain/daily_challenge.dart';
import 'package:final_proyect/features/note_reading/domain/note_round.dart';
import 'package:final_proyect/features/note_reading/presentation/reading_labels.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/date_keys.dart';
import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Today's challenge: what it asks, or that it's already been rewarded.
class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({
    super.key,
    required this.user,
    required this.path,
    required this.now,
  });

  final UserProfile user;
  final LessonPath path;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final today = dateKey(now);
    final done = user.challengeDate == today;
    final contents = DailyChallenge.forDay(today, path).contents;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  done ? Icons.check_circle : Icons.bolt,
                  size: 32,
                  color: done ? AppColors.success : AppColors.accent,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n.challengeTitle,
                    style: textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (done)
              Text(l10n.challengeDone)
            else ...[
              Text(
                l10n.challengeRules(
                  Scoring.challengeNotes,
                  NoteRound.length.inSeconds,
                  Scoring.passingPercent,
                  Scoring.challengeXp,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                contents.map(l10n.readingTitle).join(' · '),
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: l10n.challengeStart,
                onPressed: () => context.push(Routes.dailyChallenge),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
