import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/date_keys.dart';
import 'package:final_proyect/features/progress/domain/progress_status.dart';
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
  });

  /// Added to total XP, and to daily and weekly XP.
  final int xp;
  final String today;
  final int streakCount;

  /// True to add to today's XP; false to start it over.
  final bool sameDay;
  final String week;
  final bool sameWeek;

  final UnitId unit;

  /// Passing rounds of [unit] after this one.
  final int unitRounds;
  final bool unitAdvanced;

  final Map<String, SkillTally> skills;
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

  final before = user.unitProgress[round.unit] ?? 0;
  final advanced = round.passes && before < UnitId.roundsToComplete;

  return ProgressUpdate(
    xp: round.xp,
    today: today,
    streakCount: streak,
    sameDay: user.dailyDate == today,
    week: week,
    sameWeek: publicProfile.weekId == week,
    unit: round.unit,
    unitRounds: advanced ? before + 1 : before,
    unitAdvanced: advanced,
    skills: tallyBySkill(round.answers),
  );
}
