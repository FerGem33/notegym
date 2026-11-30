/// What stored progress means today. Stored values aren't reset by time
/// passing, so always read them through these.
library;

import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/date_keys.dart';

/// The calendar day before [now]. Built from date parts, so clock changes
/// can't skip or repeat a day.
String previousDateKey(DateTime now) =>
    dateKey(DateTime(now.year, now.month, now.day - 1));

/// The streak still alive at [now] (local time): it lasts through the day
/// after the last practice.
int currentStreak(UserProfile user, DateTime now) {
  final last = user.lastPracticeDate;
  return last == dateKey(now) || last == previousDateKey(now)
      ? user.streakCount
      : 0;
}

int xpToday(UserProfile user, DateTime now) =>
    user.dailyDate == dateKey(now) ? user.dailyXp : 0;

int xpThisWeek(PublicProfile profile, DateTime now) =>
    profile.weekId == weekId(now) ? profile.weeklyXp : 0;
