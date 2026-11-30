import 'dart:math';

import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/date_keys.dart';
import 'package:final_proyect/features/progress/domain/progress_status.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';

/// What saving a round changes.
class ProgressUpdate {
  const ProgressUpdate({
    required this.xp,
    required this.today,
    required this.streakCount,
    required this.sameDay,
    required this.week,
    required this.sameWeek,
    required this.unit,
    required this.unitRounds,
    required this.unitAdvanced,
    required this.skills,
    this.challengeDate,
  });

  /// Added to total XP, and to daily and weekly XP.
  final int xp;
  final String today;
  final int streakCount;

  /// True to add to today's XP; false to start it over.
  final bool sameDay;
  final String week;
  final bool sameWeek;

  /// Null for the daily challenge.
  final UnitId? unit;

  /// Passing rounds of [unit] after this one; null without a unit.
  final int? unitRounds;
  final bool unitAdvanced;

  final Map<String, SkillTally> skills;

  /// Set when this round earns the daily challenge reward, which [xp] then
  /// includes.
  final String? challengeDate;

  bool get rewardsChallenge => challengeDate != null;
}

/// Works out the changes for [round], finished at [now] (local time), from the
/// latest stored profile, including writes not yet synced.
ProgressUpdate planProgress({
  required UserProfile user,
  required PublicProfile publicProfile,
  required CompletedRound round,
  required DateTime now,
}) {
  assert(round.countsAsPractice, 'An empty round is not saved');
  final today = dateKey(now);
  final week = weekId(now);

  final int streak;
  if (user.lastPracticeDate == today) {
    streak = user.streakCount;
  } else if (user.lastPracticeDate == previousDateKey(now)) {
    streak = user.streakCount + 1;
  } else {
    streak = 1;
  }

  final unit = round.unit;
  final before = unit == null ? null : user.unitProgress[unit] ?? 0;
  final advanced =
      before != null && round.passes && before < UnitId.roundsToComplete;

  // Once a day: the stored date says which challenge was already rewarded.
  final rewards =
      round.completesChallenge && user.challengeDate != round.challengeDate;

  return ProgressUpdate(
    xp: rewards
        ? min(Scoring.maxXpPerRound, round.xp + Scoring.challengeXp)
        : round.xp,
    challengeDate: rewards ? round.challengeDate : null,
    today: today,
    streakCount: streak,
    sameDay: user.dailyDate == today,
    week: week,
    sameWeek: publicProfile.weekId == week,
    unit: unit,
    unitRounds: advanced ? before + 1 : before,
    unitAdvanced: advanced,
    skills: tallyBySkill(round.answers),
  );
}
