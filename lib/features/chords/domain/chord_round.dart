import 'dart:math';

import 'package:final_proyect/core/music/chord.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';

/// Three notes heard together.
class ChordQuestion {
  const ChordQuestion(this.root, this.quality);

  final Pitch root;
  final ChordQuality quality;

  /// Exactly what is played, all at once.
  List<Pitch> get notes => quality.on(root);

  String get skillId => SkillIds.chord(quality.id);

  @override
  bool operator ==(Object other) =>
      other is ChordQuestion && other.root == root && other.quality == quality;

  @override
  int get hashCode => Object.hash(root, quality);

  @override
  String toString() => '${quality.id} on ${root.code}';
}

/// Picks random qualities on random roots.
class ChordGenerator {
  ChordGenerator(this._random);

  /// Roots from C3 to B4, so the top note stays below C6.
  static const lowestRoot = 48;
  static const highestRoot = 71;

  final Random _random;
  ChordQuestion? _previous;

  /// Never repeats the previous question exactly. The same quality may come
  /// twice, on another root: ruling it out would give away the answer.
  ChordQuestion next() {
    const choices = ChordQuality.values;
    ChordQuestion question;
    do {
      question = ChordQuestion(
        Pitch.fromMidi(
          lowestRoot + _random.nextInt(highestRoot - lowestRoot + 1),
        ),
        choices[_random.nextInt(choices.length)],
      );
    } while (question == _previous);
    return _previous = question;
  }
}

/// The result of the answer on screen.
class ChordFeedback {
  const ChordFeedback({required this.chosen, required this.expected});

  final ChordQuality chosen;
  final ChordQuality expected;

  bool get correct => chosen == expected;
}

/// A round of ten questions. Untimed: the player moves on with [next].
class ChordRound {
  ChordRound(Random random) : _generator = ChordGenerator(random) {
    _question = _generator.next();
  }

  static const length = 10;

  final ChordGenerator _generator;
  final _answers = <SkillAnswer>[];
  late ChordQuestion _question;
  ChordFeedback? _feedback;
  bool _finished = false;

  ChordQuestion get question => _question;

  /// Set once the current question is answered.
  ChordFeedback? get feedback => _feedback;

  /// 1 to [length].
  int get questionNumber => _feedback == null ? answered + 1 : answered;

  int get answered => _answers.length;
  int get correct => _answers.where((answer) => answer.correct).length;
  bool get isLastQuestion => answered == length;
  bool get isFinished => _finished;

  /// Returns null if the question is already answered.
  ChordFeedback? answer(ChordQuality choice) {
    if (_finished || _feedback != null) return null;
    final feedback = ChordFeedback(chosen: choice, expected: _question.quality);
    _answers.add(
      SkillAnswer(
        _question.skillId,
        correct: feedback.correct,
        // Saved as a confusion count for the quality that was asked.
        confusedWith: feedback.correct ? null : choice.id,
      ),
    );
    return _feedback = feedback;
  }

  /// Moves on after an answer: to the next question, or ends the round.
  void next() {
    if (_feedback == null || _finished) return;
    if (isLastQuestion) {
      _finished = true;
      return;
    }
    _feedback = null;
    _question = _generator.next();
  }

  CompletedRound get result {
    assert(_finished, 'The round is still running');
    return CompletedRound(unit: UnitId.chords, answers: _answers);
  }
}
