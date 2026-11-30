import 'dart:async';
import 'dart:math';

import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/note_reading/domain/note_round.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Replaceable with a seeded generator in tests.
final roundRandomProvider = Provider<Random>((ref) => Random());

/// Runs a [NoteRound] against a real timer. The timer only exists while the
/// round is playing.
class NoteRoundController extends ChangeNotifier {
  NoteRoundController(ReadingContent content, Random random)
    : round = NoteRound(content, random);

  static const tick = Duration(milliseconds: 100);

  final NoteRound round;
  Timer? _timer;

  void start() => _change(round.start);
  void pause() => _change(round.pause);
  void resume() => _change(round.resume);

  AnswerFeedback? answer(Pitch key) {
    final feedback = round.answer(key);
    if (feedback != null) notifyListeners();
    return feedback;
  }

  void _change(VoidCallback change) {
    final before = round.phase;
    change();
    if (round.phase == before) return;
    _syncTimer();
    notifyListeners();
  }

  void _syncTimer() {
    if (round.phase != RoundPhase.playing) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    var counted = 0;
    _timer ??= Timer.periodic(tick, (timer) {
      // Counts every tick that was due, even if the app was too busy to run
      // some of them.
      round.advance(tick * (timer.tick - counted));
      counted = timer.tick;
      if (round.phase == RoundPhase.finished) _syncTimer();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
