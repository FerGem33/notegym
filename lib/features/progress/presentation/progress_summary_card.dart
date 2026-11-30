import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:final_proyect/features/progress/domain/progress_status.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/presentation/now_provider.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// XP, streak and today's goal, live. Shown on Home and on lesson screens.
class ProgressSummaryCard extends ConsumerWidget {
  const ProgressSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(userProgressProvider);
    final publicProfile = ref.watch(publicProgressProvider);

    void retry() {
      ref
        ..invalidate(profileSyncProvider)
        ..invalidate(userProgressProvider)
        ..invalidate(publicProgressProvider);
    }

    if (user.hasError || publicProfile.hasError) {
      return ErrorView(
        title: l10n.progressErrorTitle,
        message: l10n.progressErrorMessage,
        onRetry: retry,
      );
    }
    if (!user.hasValue || !publicProfile.hasValue) return const LoadingView();
    if (user.value == null || publicProfile.value == null) {
      // For example, a first start without a connection.
      return EmptyView(
        title: l10n.progressMissingTitle,
        message: l10n.progressMissingMessage,
        icon: Icons.cloud_off_outlined,
        action: TextButton.icon(
          onPressed: retry,
          icon: const Icon(Icons.refresh),
          label: Text(l10n.retry),
        ),
      );
    }
    return _Summary(
      user: user.value!,
      publicProfile: publicProfile.value!,
      now: ref.watch(nowProvider),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.user,
    required this.publicProfile,
    required this.now,
  });

  final UserProfile user;
  final PublicProfile publicProfile;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final today = xpToday(user, now);

    Widget stat(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: AppColors.accent),
        const SizedBox(width: AppSpacing.xs),
        Flexible(child: Text(text, style: textTheme.titleSmall)),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.sm,
              children: [
                stat(Icons.star, l10n.totalXp(user.totalXp)),
                stat(
                  Icons.local_fire_department,
                  l10n.streakDays(currentStreak(user, now)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.dailyGoal(today, Scoring.dailyGoalXp)),
            if (today >= Scoring.dailyGoalXp)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 20,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        l10n.dailyGoalReached,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            // The line above already says this to screen readers.
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: (today / Scoring.dailyGoalXp).clamp(0, 1),
                minHeight: 8,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.weekXp(xpThisWeek(publicProfile, now)),
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
