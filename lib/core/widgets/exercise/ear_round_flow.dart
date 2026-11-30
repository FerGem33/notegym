import 'dart:async';

import 'package:final_proyect/core/audio/piano_player.dart';
import 'package:final_proyect/core/widgets/exercise/quit_round_dialog.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What every ear training round does around its questions: automatic play,
/// replay, moving on and quitting. Each exercise keeps its own rules.
mixin EarRoundFlow<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Lets the screen transition and the previous answer finish before a new
  /// question plays.
  static const autoPlayDelay = Duration(milliseconds: 400);

  /// Set when the round starts.
  PianoPlayer? piano;
  Timer? _autoPlay;
  bool _askingToQuit = false;
  bool _finished = false;

  /// Plays the current question.
  void playQuestion(PianoPlayer piano);

  void scheduleAutoPlay() {
    _autoPlay?.cancel();
    _autoPlay = Timer(autoPlayDelay, replay);
  }

  /// Also the replay button. Silent if the screen is covered or hidden.
  void replay() {
    _autoPlay?.cancel();
    if (piano case final player?) playQuestion(player);
  }

  void answerHaptic({required bool correct}) {
    if (correct) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  /// After an answer: [moveOn] advances the round. Then the next question
  /// plays or, once [isFinished], [onFinished] runs, only once.
  void advance({
    required VoidCallback moveOn,
    required bool Function() isFinished,
    required VoidCallback onFinished,
  }) {
    // Don't let the last sound run into the next question.
    piano?.stop();
    moveOn();
    if (!isFinished()) {
      setState(() {});
      scheduleAutoPlay();
      return;
    }
    if (_finished) return;
    _finished = true;
    onFinished();
  }

  /// Quitting saves nothing.
  Future<void> confirmQuit() async {
    if (_askingToQuit) return;
    _askingToQuit = true;
    _autoPlay?.cancel();
    final quit = await confirmQuitRound(context);
    _askingToQuit = false;
    if (quit && mounted) context.pop();
  }

  @override
  void dispose() {
    _autoPlay?.cancel();
    super.dispose();
  }
}
