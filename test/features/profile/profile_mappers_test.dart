import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/features/profile/data/profile_mappers.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter_test/flutter_test.dart';

const _serverTime = '<serverTimestamp>';

/// Also written through the real rules by firebase-tests.
Map<String, dynamic> _fixture() => jsonDecode(
  File('firebase-tests/fixtures/new_profile.json').readAsStringSync(),
) as Map<String, dynamic>;

void main() {
  test('contract: new documents are what the rules tests accept', () {
    final fixture = _fixture();

    expect(
      newUserData(
        const UserProfile(displayName: 'Ana', language: 'es'),
        createdAt: _serverTime,
      ),
      fixture['user'],
    );
    expect(
      publicProfileData(
        const PublicProfile(
          displayName: 'Ana',
          friendCode: 'ABCD2345',
          weekId: '2026-W48',
        ),
      ),
      fixture['publicProfile'],
    );
    expect(
      friendCodeData(
        const FriendCodeEntry(
          code: 'ABCD2345',
          uid: 'alice',
          displayName: 'Ana',
        ),
      ),
      fixture['friendCode'],
    );
  });

  test('a user profile survives the round trip', () {
    final created = DateTime.utc(2026, 11, 28, 12);
    final data = newUserData(
      const UserProfile(
        displayName: 'Ana',
        language: 'en',
        totalXp: 120,
        streakCount: 3,
        lastPracticeDate: '2026-11-28',
        dailyXp: 20,
        dailyDate: '2026-11-28',
        unitProgress: {UnitId.treble: 3, UnitId.bass: 1},
      ),
      createdAt: Timestamp.fromDate(created),
    );

    final profile = userProfileFromMap(data);

    expect(profile.totalXp, 120);
    expect(profile.streakCount, 3);
    expect(profile.lastPracticeDate, '2026-11-28');
    expect(profile.challengeDate, isNull);
    expect(profile.unitProgress, {UnitId.treble: 3, UnitId.bass: 1});
    expect(profile.createdAt!.toUtc(), created);
  });

  test('a pending server time reads as null', () {
    final data = _fixture()['user'] as Map<String, dynamic>
      ..['createdAt'] = null;
    expect(userProfileFromMap(data).createdAt, isNull);
  });

  test('a public profile reads back', () {
    final profile = publicProfileFromMap(
      _fixture()['publicProfile'] as Map<String, dynamic>,
    );
    expect(
      (profile.displayName, profile.friendCode, profile.weekId),
      ('Ana', 'ABCD2345', '2026-W48'),
    );
  });

  test('malformed documents are rejected', () {
    final user = _fixture()['user'] as Map<String, dynamic>..remove('totalXp');
    expect(() => userProfileFromMap(user), throwsFormatException);
    expect(
      () => publicProfileFromMap({'displayName': 'Ana'}),
      throwsFormatException,
    );
  });
}
