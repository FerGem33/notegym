import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';

/// One answered question.
class SkillAnswer {
  const SkillAnswer(this.skillId, {required this.correct, this.confusedWith});

  /// See `SkillIds`.
  final String skillId;
  final bool correct;

  /// The wrong answer chosen, counted for interval and chord skills.
  final String? confusedWith;
}

/// A finished round of any exercise. A quit round never becomes one.
class CompletedRound {
  CompletedRound({
    required UnitId this.unit,
    required List<SkillAnswer> answers,
  }) : challengeDate = null,
       answers = List.unmodifiable(answers);

  /// A daily challenge round. [date] is the day it was generated for.
  CompletedRound.dailyChallenge({
    required String date,
    required List<SkillAnswer> answers,
  }) : unit = null,
       challengeDate = date,
       answers = List.unmodifiable(answers);

  /// The lesson path unit this round practices. Null for the daily challenge,
  /// which mixes units and counts toward none.
  final UnitId? unit;

  /// Set only for the daily challenge.
  final String? challengeDate;
  final List<SkillAnswer> answers;

  int get answered => answers.length;
  int get correct => answers.where((answer) => answer.correct).length;

  /// Whole percent, rounded down, so it never overstates.
  int get accuracyPercent => answered == 0 ? 0 : correct * 100 ~/ answered;

  bool get passes => Scoring.passes(correct: correct, answered: answered);
  int get bonus => Scoring.bonus(correct: correct, answered: answered);

  /// Without the daily challenge reward, which depends on what's stored.
  int get xp => Scoring.xp(correct: correct, answered: answered);

  bool get completesChallenge =>
      challengeDate != null &&
      Scoring.completesChallenge(correct: correct, answered: answered);

  /// A round with no answers isn't practice: it saves nothing, so it can't
  /// keep a streak alive.
  bool get countsAsPractice => answered > 0;
}

/// Totals for one skill within a round.
class SkillTally {
  int attempts = 0;
  int correct = 0;
  final confusions = <String, int>{};
}

Map<String, SkillTally> tallyBySkill(List<SkillAnswer> answers) {
  final tallies = <String, SkillTally>{};
  for (final answer in answers) {
    final tally = tallies.putIfAbsent(answer.skillId, SkillTally.new)
      ..attempts += 1;
    if (answer.correct) {
      tally.correct += 1;
    } else if (answer.confusedWith case final other?) {
      tally.confusions[other] = (tally.confusions[other] ?? 0) + 1;
    }
  }
  return tallies;
}
