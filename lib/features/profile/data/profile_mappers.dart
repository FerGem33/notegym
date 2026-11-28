import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';

/// Document shapes. Keep in step with firestore.rules; the contract test in
/// test/features/profile and firebase-tests share one fixture.

/// [createdAt] is the server timestamp sentinel.
Map<String, Object> newUserData(
  UserProfile profile, {
  required Object createdAt,
}) => {
  'displayName': profile.displayName,
  'language': profile.language,
  'totalXp': profile.totalXp,
  'streakCount': profile.streakCount,
  // Empty text means never.
  'lastPracticeDate': profile.lastPracticeDate ?? '',
  'dailyXp': profile.dailyXp,
  'dailyDate': profile.dailyDate ?? '',
  'challengeDate': profile.challengeDate ?? '',
  'unitProgress': {
    for (final MapEntry(:key, :value) in profile.unitProgress.entries)
      key.name: value,
  },
  'createdAt': createdAt,
};

Map<String, Object> publicProfileData(PublicProfile profile) => {
  'displayName': profile.displayName,
  'friendCode': profile.friendCode,
  'weekId': profile.weekId,
  'weeklyXp': profile.weeklyXp,
};

Map<String, Object> friendCodeData(FriendCodeEntry entry) => {
  'uid': entry.uid,
  'displayName': entry.displayName,
};

T _field<T>(Map<String, dynamic> data, String name) {
  final value = data[name];
  if (value is T) return value;
  throw FormatException('Invalid field: $name');
}

String? _date(Map<String, dynamic> data, String name) {
  final value = _field<String>(data, name);
  return value.isEmpty ? null : value;
}

UserProfile userProfileFromMap(Map<String, dynamic> data) {
  final progress = _field<Map<dynamic, dynamic>>(data, 'unitProgress');
  final createdAt = data['createdAt'];
  return UserProfile(
    displayName: _field(data, 'displayName'),
    language: _field(data, 'language'),
    totalXp: _field(data, 'totalXp'),
    streakCount: _field(data, 'streakCount'),
    lastPracticeDate: _date(data, 'lastPracticeDate'),
    dailyXp: _field(data, 'dailyXp'),
    dailyDate: _date(data, 'dailyDate'),
    challengeDate: _date(data, 'challengeDate'),
    unitProgress: {
      for (final unit in UnitId.values)
        if (progress[unit.name] case final int rounds) unit: rounds,
    },
    createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
  );
}

PublicProfile publicProfileFromMap(Map<String, dynamic> data) => PublicProfile(
  displayName: _field(data, 'displayName'),
  friendCode: _field(data, 'friendCode'),
  weekId: _field(data, 'weekId'),
  weeklyXp: _field(data, 'weeklyXp'),
);
