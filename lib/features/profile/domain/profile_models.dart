import 'package:final_proyect/features/progress/domain/unit_id.dart';

/// `users/{uid}`: private to its owner.
class UserProfile {
  const UserProfile({
    required this.displayName,
    required this.language,
    this.totalXp = 0,
    this.streakCount = 0,
    this.lastPracticeDate,
    this.dailyXp = 0,
    this.dailyDate,
    this.challengeDate,
    this.unitProgress = const {},
    this.createdAt,
  });

  final String displayName;

  /// `en` or `es`.
  final String language;
  final int totalXp;
  final int streakCount;

  /// Dates are `YYYY-MM-DD` keys; null means never.
  final String? lastPracticeDate;
  final int dailyXp;
  final String? dailyDate;
  final String? challengeDate;

  /// Passing rounds per unit. Missing units have none.
  final Map<UnitId, int> unitProgress;

  /// Null while the server time is pending.
  final DateTime? createdAt;
}

/// `publicProfiles/{uid}`: what accepted friends will see.
class PublicProfile {
  const PublicProfile({
    required this.displayName,
    required this.friendCode,
    required this.weekId,
    this.weeklyXp = 0,
  });

  final String displayName;
  final String friendCode;
  final String weekId;
  final int weeklyXp;
}

/// `friendCodes/{code}`: finds who a friend code belongs to.
class FriendCodeEntry {
  const FriendCodeEntry({
    required this.code,
    required this.uid,
    required this.displayName,
  });

  final String code;
  final String uid;
  final String displayName;
}
