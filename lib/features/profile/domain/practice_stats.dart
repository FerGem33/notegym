/// What the skill stats say about the user's practice. Pure Dart.
library;

import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';

/// A skill needs this many answers before it can be a weak spot.
const weakSpotMinAttempts = 3;

/// How many weak spots are shown.
const weakSpotLimit = 5;

enum SkillKind {
  reading('read_'),
  intervals('interval_'),
  chords('chord_');

  const SkillKind(this.prefix);

  /// How its skill IDs start.
  final String prefix;
}

/// Answers added up over several skills.
class AnswerTotals {
  const AnswerTotals({this.attempts = 0, this.correct = 0});

  final int attempts;
  final int correct;

  /// Whole percent, rounded down. Zero without answers.
  int get accuracyPercent => attempts == 0 ? 0 : correct * 100 ~/ attempts;
}

class WeakSpot {
  const WeakSpot({required this.stat, this.confusedWith});

  final SkillStat stat;

  /// The wrong answer chosen most often (intervals and chords).
  final String? confusedWith;

  int get accuracyPercent => stat.correct * 100 ~/ stat.attempts;
}

class PracticeStats {
  const PracticeStats({required this.totals, required this.weakSpots});

  factory PracticeStats.from(Iterable<SkillStat> stats) => PracticeStats(
    totals: {
      for (final kind in SkillKind.values)
        kind: stats
            .where((stat) => stat.skillId.startsWith(kind.prefix))
            .fold(
              const AnswerTotals(),
              (sum, stat) => AnswerTotals(
                attempts: sum.attempts + stat.attempts,
                correct: sum.correct + stat.correct,
              ),
            ),
    },
    weakSpots: findWeakSpots(stats),
  );

  final Map<SkillKind, AnswerTotals> totals;
  final List<WeakSpot> weakSpots;

  bool get hasAnswers => totals.values.any((total) => total.attempts > 0);

  /// Whether any skill has enough answers to be judged.
  static bool canJudge(Iterable<SkillStat> stats) =>
      stats.any((stat) => stat.attempts >= weakSpotMinAttempts);
}

/// Skills answered at least [weakSpotMinAttempts] times with less than the
/// passing accuracy: lowest accuracy first, then most answers.
List<WeakSpot> findWeakSpots(Iterable<SkillStat> stats) {
  final weak =
      stats
          .where(
            (stat) =>
                stat.attempts >= weakSpotMinAttempts &&
                // Integers, so exactly the passing accuracy isn't weak.
                stat.correct * 100 < stat.attempts * Scoring.passingPercent,
          )
          .toList()
        ..sort((a, b) {
          // Compares a.correct / a.attempts with b's, without fractions.
          final byAccuracy = (a.correct * b.attempts).compareTo(
            b.correct * a.attempts,
          );
          if (byAccuracy != 0) return byAccuracy;
          final byAttempts = b.attempts.compareTo(a.attempts);
          return byAttempts != 0 ? byAttempts : a.skillId.compareTo(b.skillId);
        });
  return [
    for (final stat in weak.take(weakSpotLimit))
      WeakSpot(stat: stat, confusedWith: _mostChosen(stat)),
  ];
}

/// Ties go to the answer listed first in [SkillIds].
String? _mostChosen(SkillStat stat) {
  String? chosen;
  var most = 0;
  for (final answer in SkillIds.answersFor(stat.skillId)) {
    final times = stat.confusions[answer] ?? 0;
    if (times > most) {
      chosen = answer;
      most = times;
    }
  }
  return chosen;
}
