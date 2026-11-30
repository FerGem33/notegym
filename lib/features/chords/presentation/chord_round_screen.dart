import 'dart:async';

import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/audio/audio_providers.dart';
import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/chord.dart';
import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/core/widgets/exercise/ear_round_flow.dart';
import 'package:final_proyect/core/widgets/exercise/ear_round_view.dart';
import 'package:final_proyect/features/chords/domain/chord_round.dart';
import 'package:final_proyect/features/chords/presentation/chord_labels.dart';
import 'package:final_proyect/features/chords/presentation/chord_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A ten-question chord quality ear training round.
class ChordRoundScreen extends ConsumerStatefulWidget {
  const ChordRoundScreen({super.key});

  @override
  ConsumerState<ChordRoundScreen> createState() => _ChordRoundScreenState();
}

class _ChordRoundScreenState extends ConsumerState<ChordRoundScreen>
    with EarRoundFlow {
  /// Created once the sounds are ready.
  ChordRound? _round;

  void _startWhenReady() {
    if (_round != null) return;
    final player = ref.read(pianoPlayerProvider).value;
    if (player == null) return;
    setState(() {
      piano = player;
      _round = ChordRound(ref.read(chordRandomProvider));
    });
    scheduleAutoPlay();
  }

  @override
  void playQuestion(PianoPlayer piano) =>
      piano.playChord(_round!.question.notes);

  void _answer(ChordQuality choice) {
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
              .finish(round.result, replayPath: Routes.chordRound),
        );
        context.pushReplacement(Routes.results);
      },
    );
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      pianoPlayerProvider,
      (_, _) => scheduleMicrotask(() {
        if (mounted) _startWhenReady();
      }),
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final round = _round;
    return EarRoundScaffold(
      title: context.l10n.chordsTitle,
      // Leaving a started round asks first.
      canPop: round == null || round.isFinished,
      onBlockedPop: confirmQuit,
      playing: round == null ? null : _playing(context, round),
    );
  }

  Widget _playing(BuildContext context, ChordRound round) {
    final l10n = context.l10n;
    final feedback = round.feedback;
    // Lower case: the name is inside a sentence in both languages.
    String inSentence(ChordQuality quality) =>
        l10n.chordName(quality).toLowerCase();

    return EarRoundView(
      number: round.questionNumber,
      answered: round.answered,
      length: ChordRound.length,
      question: l10n.chordQuestion,
      hint: l10n.earHint,
      onReplay: replay,
      feedback: feedback == null
          ? null
          : (
              correct: feedback.correct,
              message: feedback.correct
                  ? l10n.chordCorrect(inSentence(feedback.expected))
                  : l10n.chordWrong(inSentence(feedback.expected)),
            ),
      onNext: _next,
      options: [
        for (final quality in ChordQuality.values)
          AnswerOption(
            key: ValueKey('option-${quality.id}'),
            label: l10n.chordName(quality),
            mark: answerMarkFor(
              quality,
              expected: feedback?.expected,
              chosen: feedback?.chosen,
            ),
            onPressed: feedback == null ? () => _answer(quality) : null,
          ),
      ],
    );
  }
}
