import 'dart:math';

import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';

/// Picks questions at random, never asking for the same key on the same clef
/// twice in a row.
class QuestionGenerator {
  QuestionGenerator(this.content, this._random);

  final ReadingContent content;
  final Random _random;
  ReadingQuestion? _previous;

  ReadingQuestion next() {
    final previous = _previous;
    final choices = [
      for (final question in content.questions)
        if (previous == null ||
            question.clef != previous.clef ||
            question.pitch.midi != previous.pitch.midi)
          question,
    ];
    return _previous = choices[_random.nextInt(choices.length)];
  }
}

enum RoundPhase {
  /// Waiting to start, for example while sounds load.
  ready,
  playing,
  paused,
  finished,
}

/// The result of the answer on screen.
class AnswerFeedback {
  const AnswerFeedback({required this.key, required this.correct});

  /// The key that was pressed.
  final Pitch key;
  final bool correct;
}

/// A timed round, without timers: something else reports time passing with
/// [advance].
class NoteRound {
  NoteRound(this.content, Random random)
    : _generator = QuestionGenerator(content, random) {
    _question = _generator.next();
  }

  static const length = Duration(seconds: 60);

  /// How long feedback stays before the next note. Longer after a mistake, to
  /// read the right answer.
  static const correctPause = Duration(milliseconds: 600);
  static const wrongPause = Duration(milliseconds: 1600);

  final ReadingContent content;
  final QuestionGenerator _generator;
  final _answers = <SkillAnswer>[];
  late ReadingQuestion _question;
  AnswerFeedback? _feedback;
  Duration _feedbackLeft = Duration.zero;
  Duration _remaining = length;
  RoundPhase _phase = RoundPhase.ready;
  int _run = 0;

  RoundPhase get phase => _phase;
  ReadingQuestion get question => _question;

  /// Set while the last answer is being shown.
  AnswerFeedback? get feedback => _feedback;

  Duration get remaining => _remaining;
  int get answered => _answers.length;
  int get correct => _answers.where((answer) => answer.correct).length;

  /// Correct answers in a row.
  int get run => _run;

  void start() {
    if (_phase == RoundPhase.ready) _phase = RoundPhase.playing;
  }

  void pause() {
    if (_phase == RoundPhase.playing) _phase = RoundPhase.paused;
  }

  void resume() {
    if (_phase == RoundPhase.paused) _phase = RoundPhase.playing;
  }

  /// Returns null if no answer is expected now: only the first key for each
  /// note counts.
  AnswerFeedback? answer(Pitch key) {
    if (_phase != RoundPhase.playing || _feedback != null) return null;
    final correct = _question.isAnsweredBy(key);
    _answers.add(SkillAnswer(_question.skillId, correct: correct));
    _run = correct ? _run + 1 : 0;
    _feedbackLeft = correct ? correctPause : wrongPause;
    return _feedback = AnswerFeedback(key: key, correct: correct);
  }

  /// Moves the clock while playing.
  void advance(Duration time) {
    if (_phase != RoundPhase.playing) return;
    _remaining -= time;
    if (_remaining <= Duration.zero) {
      _remaining = Duration.zero;
      _phase = RoundPhase.finished;
      return;
    }
    if (_feedback == null) return;
    _feedbackLeft -= time;
    if (_feedbackLeft <= Duration.zero) {
      _feedback = null;
      _question = _generator.next();
    }
  }

  CompletedRound get result {
    assert(_phase == RoundPhase.finished, 'The round is still running');
    return CompletedRound(unit: content.unit, answers: _answers);
  }
}
