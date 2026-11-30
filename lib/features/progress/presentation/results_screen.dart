import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/app/theme/app_motion.dart';
import 'package:final_proyect/core/haptics.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/appear.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/screen_title.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:final_proyect/features/progress/presentation/unit_labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Score, accuracy and XP of the last round, for every exercise.
class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final last = ref.watch(lastRoundProvider);
    final backButton = TextButton(
      onPressed: () => context.go(Routes.learn),
      child: Text(l10n.backToLearn),
    );

    if (last == null) {
      return Scaffold(
        body: ScreenBody(
          centered: true,
          children: [
            EmptyView(
              title: l10n.resultsEmptyTitle,
              message: l10n.resultsEmptyMessage,
              icon: Icons.emoji_events_outlined,
            ),
            backButton,
          ],
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final round = last.round;
    const gap = SizedBox(height: AppSpacing.lg);
    final capped = last.xp == Scoring.maxXpPerRound;
    final unit = round.unit;

    return Scaffold(
      body: ScreenBody(
        centered: true,
        children: [
          _Trophy(celebrate: round.passes || round.completesChallenge),
          const SizedBox(height: AppSpacing.sm),
          ScreenTitle(l10n.resultsTitle, textAlign: TextAlign.center),
          gap,
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  _XpCounter(xp: last.xp),
                  if (round.bonus > 0)
                    Text(
                      l10n.resultsBonus(round.bonus),
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.accent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (last.challengeRewarded)
                    Text(
                      l10n.resultsChallengeReward(Scoring.challengeXp),
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.accent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (capped)
                    Text(
                      l10n.resultsXpCap(Scoring.maxXpPerRound),
                      style: textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  gap,
                  Text(
                    l10n.resultsScore(round.correct, round.answered),
                    style: textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    l10n.resultsAccuracy(round.accuracyPercent),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          gap,
          if (unit == null)
            _ChallengeOutcome(last: last)
          else
            Text(
              !round.passes
                  ? l10n.resultsNotPassed(
                      Scoring.passingPercent,
                      Scoring.passingAnswers,
                    )
                  : last.unitRounds == null
                  ? l10n.resultsPassed
                  : l10n.resultsUnit(
                      l10n.unitName(unit),
                      l10n.unitStatus(last.unitRounds!),
                    ),
              textAlign: TextAlign.center,
            ),
          gap,
          _SaveStatusView(
            status: last.status,
            onRetry: ref.read(lastRoundProvider.notifier).retry,
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: l10n.playAgain,
            onPressed: () => context.pushReplacement(last.replayPath),
          ),
          const SizedBox(height: AppSpacing.sm),
          backButton,
        ],
      ),
    );
  }
}

/// Pops in. After a passed round or a completed challenge it also vibrates,
/// once.
class _Trophy extends StatefulWidget {
  const _Trophy({required this.celebrate});

  final bool celebrate;

  @override
  State<_Trophy> createState() => _TrophyState();
}

class _TrophyState extends State<_Trophy> {
  @override
  void initState() {
    super.initState();
    if (widget.celebrate) AppHaptics.roundPassed();
  }

  @override
  Widget build(BuildContext context) => const Appear(
    duration: AppMotion.slow,
    from: 0.4,
    child: Icon(
      Icons.emoji_events,
      size: AppSizes.largeIcon,
      color: AppColors.accent,
    ),
  );
}

/// Whether the daily challenge was completed and rewarded.
class _ChallengeOutcome extends StatelessWidget {
  const _ChallengeOutcome({required this.last});

  final LastRound last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String text;
    if (!last.round.completesChallenge) {
      text = l10n.challengeNotCompleted(
        Scoring.challengeNotes,
        Scoring.passingPercent,
      );
    } else if (last.savedXp != null && !last.challengeRewarded) {
      text = l10n.challengeAlreadyRewarded;
    } else {
      text = l10n.challengeCompleted;
    }
    return Text(text, textAlign: TextAlign.center);
  }
}

/// Counts up to the XP earned, unless animations are turned off.
class _XpCounter extends StatelessWidget {
  const _XpCounter({required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.resultsXp(xp),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: xp.toDouble()),
        duration: AppMotion.of(context, AppMotion.slow),
        // Shrinks instead of splitting "XP" onto a second line.
        builder: (context, value, _) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.resultsXp(value.round()),
            style: Theme.of(context).textTheme.displaySmall
                ?.copyWith(color: AppColors.accent),
          ),
        ),
      ),
    );
  }
}

class _SaveStatusView extends StatelessWidget {
  const _SaveStatusView({required this.status, required this.onRetry});

  final SaveStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, color, text) = switch (status) {
      SaveStatus.nothingToSave => (
        Icons.info_outline,
        AppColors.textSecondary,
        l10n.saveNothing,
      ),
      SaveStatus.saving => (Icons.sync, AppColors.textSecondary, l10n.saving),
      SaveStatus.waitingForServer => (
        Icons.cloud_upload_outlined,
        AppColors.accent,
        l10n.saveWaiting,
      ),
      SaveStatus.synced => (
        Icons.cloud_done_outlined,
        AppColors.success,
        l10n.saveSynced,
      ),
      SaveStatus.failed => (
        Icons.error_outline,
        AppColors.error,
        l10n.saveFailed,
      ),
    };
    return Column(
      children: [
        Semantics(
          container: true,
          liveRegion: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: AppSpacing.sm),
              Flexible(child: Text(text)),
            ],
          ),
        ),
        if (status == SaveStatus.failed)
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
      ],
    );
  }
}
