import 'dart:math';

/// Round rules shared by every exercise. Values are from docs/PRODUCT.md.
abstract final class Scoring {
  static const xpPerCorrect = 2;
  static const accuracyBonus = 10;

  /// A round "passes", earning the bonus and counting toward its unit, with
  /// this accuracy and at least this many answers.
  static const passingPercent = 80;
  static const passingAnswers = 10;

  /// firestore.rules reject a write that adds more than this, which would
  /// lose the whole round, so a round never earns more.
  static const maxXpPerRound = 200;

  static const dailyGoalXp = 50;

  /// The daily challenge asks this many notes. Answering all of them and
  /// passing earns [challengeXp] on top of the round's XP, once a day.
  static const challengeNotes = 20;
  static const challengeXp = 40;

  static bool completesChallenge({
    required int correct,
    required int answered,
  }) =>
      answered >= challengeNotes &&
      passes(correct: correct, answered: answered);

  static bool passes({required int correct, required int answered}) =>
      answered >= passingAnswers &&
      // Integers, so exactly 80% can't be lost to rounding.
      correct * 100 >= answered * passingPercent;

  static int bonus({required int correct, required int answered}) =>
      passes(correct: correct, answered: answered) ? accuracyBonus : 0;

  static int xp({required int correct, required int answered}) => min(
    maxXpPerRound,
    correct * xpPerCorrect + bonus(correct: correct, answered: answered),
  );
}
