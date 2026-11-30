import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/audio/piano_audio_scope.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/exercise/answer_banner.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The frame of an ear training round: the piano's sound, the quit guard, and
/// loading or a sound error until the round starts.
class EarRoundScaffold extends StatelessWidget {
  const EarRoundScaffold({
    super.key,
    required this.title,
    required this.canPop,
    required this.onBlockedPop,
    required this.playing,
  });

  /// The exercise's name, shown while the round is prepared.
  final String title;

  /// False while a round is running: leaving it asks first.
  final bool canPop;
  final VoidCallback onBlockedPop;

  /// Null until the round starts.
  final Widget? playing;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBlockedPop();
      },
      child: PianoAudioScope(
        builder: (context, piano, retry) => Scaffold(
          body:
              playing ?? _Preparing(title: title, piano: piano, onRetry: retry),
        ),
      ),
    );
  }
}

/// One question of an ear training round, before or after answering.
class EarRoundView extends StatelessWidget {
  const EarRoundView({
    super.key,
    required this.number,
    required this.answered,
    required this.length,
    required this.question,
    required this.hint,
    required this.onReplay,
    required this.feedback,
    required this.onNext,
    required this.options,
  });

  /// 1 to [length].
  final int number;
  final int answered;
  final int length;
  final String question;
  final String hint;
  final VoidCallback onReplay;

  /// Null until the question is answered.
  final ({bool correct, String message})? feedback;
  final VoidCallback onNext;

  /// The answer buttons.
  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: _QuestionBar(
            number: number,
            answered: answered,
            length: length,
            onClose: () => Navigator.of(context).maybePop(),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: ScreenBody(
              children: [
                Text(
                  question,
                  style: textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  hint,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: OutlinedButton.icon(
                    // Also after answering, to hear the right answer.
                    onPressed: onReplay,
                    icon: const Icon(Icons.volume_up),
                    label: Text(l10n.replay),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                // Above the options, so it and "Next" are seen without
                // scrolling.
                if (feedback case final result?) ...[
                  AnswerBanner(
                    key: ValueKey(answered),
                    correct: result.correct,
                    message: result.message,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: answered == length
                        ? l10n.seeResults
                        : l10n.nextQuestion,
                    onPressed: onNext,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                AnswerGrid(children: options),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Loading, or a sound error. Ear training can't be played without sound.
class _Preparing extends StatelessWidget {
  const _Preparing({
    required this.title,
    required this.piano,
    required this.onRetry,
  });

  final String title;
  final AsyncValue<PianoPlayer> piano;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failed = piano.hasError && !piano.isLoading;
    return ScreenBody(
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: CloseButton(),
        ),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        if (failed)
          ErrorView(
            title: l10n.audioErrorTitle,
            message: l10n.audioErrorMessage,
            onRetry: onRetry,
          )
        else
          const LoadingView(),
      ],
    );
  }
}

class _QuestionBar extends StatelessWidget {
  const _QuestionBar({
    required this.number,
    required this.answered,
    required this.length,
    required this.onClose,
  });

  final int number;
  final int answered;
  final int length;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          CloseButton(onPressed: onClose),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                value: answered / length,
                minHeight: 10,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Semantics(
            label: l10n.questionOf(number, length),
            excludeSemantics: true,
            child: Text(
              '$number/$length',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
    );
  }
}
