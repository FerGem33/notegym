import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/chord.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/chords/domain/chord_round.dart';
import 'package:final_proyect/features/chords/presentation/chord_labels.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_summary_card.dart';
import 'package:final_proyect/features/progress/presentation/unit_labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Introduces chord training and starts a round.
class ChordsScreen extends ConsumerWidget {
  const ChordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    // Starts loading the sounds before a round needs them.
    ref.watch(pianoPlayerProvider);
    final user = ref.watch(userProgressProvider).value;
    // Null while the profile loads or without one: nothing to show. Practice
    // doesn't wait for it, because the questions don't depend on it.
    final rounds = user == null ? null : user.unitProgress[UnitId.chords] ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chordsTitle)),
      body: ScreenBody(
        children: [
          const ProgressSummaryCard(),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.chordsRules(ChordRound.length, Scoring.passingPercent)),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.chordsQualities, style: textTheme.titleMedium),
                  if (rounds != null)
                    Text(
                      l10n.unitStatus(rounds),
                      style: textTheme.labelMedium?.copyWith(
                        color: rounds >= UnitId.roundsToComplete
                            ? AppColors.success
                            : AppColors.accent,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    ChordQuality.values.map(l10n.chordName).join(' · '),
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: l10n.startRound,
            onPressed: () => context.push(Routes.chordRound),
          ),
        ],
      ),
    );
  }
}
