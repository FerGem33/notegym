import 'dart:math';

import 'package:final_proyect/core/music/interval.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/intervals/domain/interval_level.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';

/// Two notes heard one after the other, the lower one first.
class IntervalQuestion {
  const IntervalQuestion(this.root, this.interval);

  final Pitch root;
  final MusicInterval interval;

  /// Exactly what is played, in order.
  List<Pitch> get notes => [root, interval.above(root)];

  String get skillId => SkillIds.interval(interval.id);

  @override
  bool operator ==(Object other) =>
      other is IntervalQuestion &&
      other.root == root &&
      other.interval == interval;

  @override
  int get hashCode => Object.hash(root, interval);

  @override
  String toString() => '${interval.id} on ${root.code}';
}

/// Picks random intervals of a level on random starting notes.
class IntervalGenerator {
  IntervalGenerator(this.level, this._random);

  /// Starting notes from C3 to B4, so the upper note stays below C6.
  static const lowestRoot = 48;
  static const highestRoot = 71;

  final IntervalLevel level;
  final Random _random;
  IntervalQuestion? _previous;

  /// Never repeats the previous question exactly. The same interval may come
  /// twice, on another note: ruling it out would give away the answer.
  IntervalQuestion next() {
    final choices = level.intervals;
    IntervalQuestion question;
    do {
      question = IntervalQuestion(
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
class IntervalFeedback {
  const IntervalFeedback({required this.chosen, required this.expected});

  final MusicInterval chosen;
  final MusicInterval expected;

  bool get correct => chosen == expected;
}

/// A round of ten questions. Untimed: the player moves on with [next].
class IntervalRound {
  IntervalRound(this.level, Random random)
    : _generator = IntervalGenerator(level, random) {
    _question = _generator.next();
  }

  static const length = 10;

  final IntervalLevel level;
  final IntervalGenerator _generator;
  final _answers = <SkillAnswer>[];
  late IntervalQuestion _question;
  IntervalFeedback? _feedback;
  bool _finished = false;

  IntervalQuestion get question => _question;

  /// Set once the current question is answered.
  IntervalFeedback? get feedback => _feedback;

  /// 1 to [length].
  int get questionNumber => _feedback == null ? answered + 1 : answered;

  int get answered => _answers.length;
  int get correct => _answers.where((answer) => answer.correct).length;
  bool get isLastQuestion => answered == length;
  bool get isFinished => _finished;

  /// Returns null if the question is already answered, or [choice] isn't
  /// offered at this level.
  IntervalFeedback? answer(MusicInterval choice) {
    if (_finished || _feedback != null || !level.intervals.contains(choice)) {
      return null;
    }
    final feedback = IntervalFeedback(
      chosen: choice,
      expected: _question.interval,
    );
    _answers.add(
      SkillAnswer(
        _question.skillId,
        correct: feedback.correct,
        // Saved as a confusion count for the interval that was asked.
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
    return CompletedRound(unit: UnitId.intervals, answers: _answers);
  }
}
