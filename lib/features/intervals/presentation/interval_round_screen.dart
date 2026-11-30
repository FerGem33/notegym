import 'dart:async';

import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/interval.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/core/widgets/exercise/ear_round_flow.dart';
import 'package:final_proyect/core/widgets/exercise/ear_round_view.dart';
import 'package:final_proyect/features/intervals/domain/interval_level.dart';
import 'package:final_proyect/features/intervals/domain/interval_round.dart';
import 'package:final_proyect/features/intervals/presentation/interval_labels.dart';
import 'package:final_proyect/features/intervals/presentation/interval_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A ten-question interval ear training round.
class IntervalRoundScreen extends ConsumerStatefulWidget {
  const IntervalRoundScreen({super.key});

  static const autoPlayDelay = EarRoundFlow.autoPlayDelay;

  @override
  ConsumerState<IntervalRoundScreen> createState() =>
      _IntervalRoundScreenState();
}

class _IntervalRoundScreenState extends ConsumerState<IntervalRoundScreen>
    with EarRoundFlow {
  /// Created once the level and the sounds are ready.
  IntervalRound? _round;

  void _startWhenReady() {
    if (_round != null) return;
    final rounds = ref.read(intervalRoundsProvider);
    final player = ref.read(pianoPlayerProvider).value;
    if (rounds == null || player == null) return;
    setState(() {
      piano = player;
      _round = IntervalRound(
        // Fixed for the whole round.
        IntervalLevel.forPassingRounds(rounds),
        ref.read(intervalRandomProvider),
      );
    });
    scheduleAutoPlay();
  }

  @override
  void playQuestion(PianoPlayer piano) =>
      piano.playSequence(_round!.question.notes);

  void _answer(MusicInterval choice) {
    final feedback = _round!.answer(choice);
    if (feedback == null) return;
    answerHaptic(correct: feedback.correct);
    setState(() {});
  }

  void _next() {
    final round = _round!;
    if (round.feedback == null) return;
    advance(
      moveOn: round.next,
      isFinished: () => round.isFinished,
      onFinished: () {
        // Not awaited: the results screen follows the saving.
        unawaited(
          ref
              .read(lastRoundProvider.notifier)
              .finish(round.result, replayPath: Routes.intervalRound),
        );
        context.pushReplacement(Routes.results);
      },
    );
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
  Widget build(BuildContext context) {
    final round = _round;
    return EarRoundScaffold(
      title: context.l10n.intervalsTitle,
      // Leaving a started round asks first.
      canPop: round == null || round.isFinished,
      onBlockedPop: confirmQuit,
      playing: round == null ? null : _playing(context, round),
    );
  }

  Widget _playing(BuildContext context, IntervalRound round) {
    final l10n = context.l10n;
    final feedback = round.feedback;

    return EarRoundView(
      number: round.questionNumber,
      answered: round.answered,
      length: IntervalRound.length,
      question: l10n.intervalQuestion,
      hint: l10n.earHint,
      onReplay: replay,
      feedback: feedback == null
          ? null
          : (
              correct: feedback.correct,
              message: feedback.correct
                  ? l10n.intervalCorrect(l10n.intervalName(feedback.expected))
                  : l10n.intervalWrong(l10n.intervalName(feedback.expected)),
            ),
      onNext: _next,
      options: [
        for (final interval in round.level.intervals)
          AnswerOption(
            key: ValueKey('option-${interval.id}'),
            label: l10n.intervalName(interval),
            mark: answerMarkFor(
              interval,
              expected: feedback?.expected,
              chosen: feedback?.chosen,
            ),
            onPressed: feedback == null ? () => _answer(interval) : null,
          ),
      ],
    );
  }
}
