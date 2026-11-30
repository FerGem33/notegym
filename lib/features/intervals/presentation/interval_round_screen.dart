import 'dart:async';

import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/audio/piano_audio_scope.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/interval.dart';
import 'package:final_proyect/core/widgets/exercise/answer_banner.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/core/widgets/exercise/quit_round_dialog.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/features/intervals/domain/interval_level.dart';
import 'package:final_proyect/features/intervals/domain/interval_round.dart';
import 'package:final_proyect/features/intervals/presentation/interval_labels.dart';
import 'package:final_proyect/features/intervals/presentation/interval_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A ten-question interval ear training round.
class IntervalRoundScreen extends ConsumerStatefulWidget {
  const IntervalRoundScreen({super.key});

  /// Lets the screen transition and the previous answer finish before a new
  /// interval plays.
  static const autoPlayDelay = Duration(milliseconds: 400);

  @override
  ConsumerState<IntervalRoundScreen> createState() =>
      _IntervalRoundScreenState();
}

class _IntervalRoundScreenState extends ConsumerState<IntervalRoundScreen> {
  /// Created once the level and the sounds are ready.
  IntervalRound? _round;
  PianoPlayer? _piano;
  Timer? _autoPlay;
  bool _askingToQuit = false;
  bool _leaving = false;

  void _startWhenReady() {
    if (_round != null) return;
    final rounds = ref.read(intervalRoundsProvider);
    final piano = ref.read(pianoPlayerProvider).value;
    if (rounds == null || piano == null) return;
    setState(() {
      _piano = piano;
      _round = IntervalRound(
        // Fixed for the whole round.
        IntervalLevel.forPassingRounds(rounds),
        ref.read(intervalRandomProvider),
      );
    });
    _scheduleAutoPlay();
  }

  void _scheduleAutoPlay() {
    _autoPlay?.cancel();
    _autoPlay = Timer(IntervalRoundScreen.autoPlayDelay, _play);
  }

  /// Also the replay button. Silent if the screen is covered or hidden.
  void _play() {
    _autoPlay?.cancel();
    _piano?.playSequence(_round!.question.notes);
  }

  void _answer(MusicInterval choice) {
    final feedback = _round!.answer(choice);
    if (feedback == null) return;
    if (feedback.correct) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.mediumImpact();
    }
    setState(() {});
  }

  void _next() {
    final round = _round!;
    if (round.feedback == null) return;
    // Don't let the last interval run into the next question.
    _piano?.stop();
    round.next();
    if (!round.isFinished) {
      setState(() {});
      _scheduleAutoPlay();
      return;
    }
    if (_leaving) return;
    _leaving = true;
    // Not awaited: the results screen follows the saving.
    unawaited(
      ref
          .read(lastRoundProvider.notifier)
          .finish(round.result, replayPath: Routes.intervalRound),
    );
    context.pushReplacement(Routes.results);
  }

  Future<void> _confirmQuit() async {
    if (_askingToQuit) return;
    _askingToQuit = true;
    _autoPlay?.cancel();
    final quit = await confirmQuitRound(context);
    _askingToQuit = false;
    // Nothing is saved.
    if (quit && mounted) context.pop();
  }

  @override
  void initState() {
    super.initState();
    void onChange() => scheduleMicrotask(() {
      if (mounted) _startWhenReady();
    });
    ref
      ..listenManual(
        pianoPlayerProvider,
        (_, _) => onChange(),
        fireImmediately: true,
      )
      ..listenManual(
        intervalRoundsProvider,
        (_, _) => onChange(),
        fireImmediately: true,
      );
  }

  @override
  void dispose() {
    _autoPlay?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final round = _round;
    return PopScope(
      // Leaving a started round asks first.
      canPop: round == null || round.isFinished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: PianoAudioScope(
        builder: (context, piano, retry) => Scaffold(
          body: round == null
              ? _Preparing(piano: piano, onRetry: retry)
              : _playing(context, round),
        ),
      ),
    );
  }

  Widget _playing(BuildContext context, IntervalRound round) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final feedback = round.feedback;

    AnswerMark markFor(MusicInterval interval) {
      if (feedback == null) return AnswerMark.none;
      if (interval == feedback.expected) return AnswerMark.correct;
      if (interval == feedback.chosen) return AnswerMark.wrong;
      return AnswerMark.faded;
    }

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: _QuestionBar(
            number: round.questionNumber,
            answered: round.answered,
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
                  l10n.intervalQuestion,
                  style: textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.intervalHint,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: OutlinedButton.icon(
                    // Also after answering, to hear the right answer.
                    onPressed: _play,
                    icon: const Icon(Icons.volume_up),
                    label: Text(l10n.replay),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                // Above the options, so it and "Next" are seen without
                // scrolling.
                if (feedback != null) ...[
                  AnswerBanner(
                    key: ValueKey(round.answered),
                    correct: feedback.correct,
                    message: feedback.correct
                        ? l10n.intervalCorrect(
                            l10n.intervalName(feedback.expected),
                          )
                        : l10n.intervalWrong(
                            l10n.intervalName(feedback.expected),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: round.isLastQuestion
                        ? l10n.seeResults
                        : l10n.nextQuestion,
                    onPressed: _next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                AnswerGrid(
                  children: [
                    for (final interval in round.level.intervals)
                      AnswerOption(
                        key: ValueKey('option-${interval.id}'),
                        label: l10n.intervalName(interval),
                        mark: markFor(interval),
                        onPressed: feedback == null
                            ? () => _answer(interval)
                            : null,
                      ),
                  ],
                ),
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
  const _Preparing({required this.piano, required this.onRetry});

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
          l10n.intervalsTitle,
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
    required this.onClose,
  });

  final int number;
  final int answered;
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
                value: answered / IntervalRound.length,
                minHeight: 10,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Semantics(
            label: l10n.questionOf(number, IntervalRound.length),
            excludeSemantics: true,
            child: Text(
              '$number/${IntervalRound.length}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
    );
  }
}
