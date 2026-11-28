import 'dart:math';

import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/profile/domain/ensure_profile.dart';
import 'package:final_proyect/features/profile/domain/friend_code.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory documents. Like Firestore, fails a read made after a write.
class MemoryTransaction implements ProfileTransaction {
  UserProfile? user;
  PublicProfile? publicProfile;
  final codes = <String, FriendCodeEntry>{};
  bool everyCodeTaken = false;

  final writes = <String>[];

  T _read<T>(T value) {
    if (writes.isNotEmpty) throw StateError('read after write');
    return value;
  }

  @override
  Future<UserProfile?> readUser() async => _read(user);

  @override
  Future<PublicProfile?> readPublicProfile() async => _read(publicProfile);

  @override
  Future<bool> friendCodeExists(String code) async =>
      _read(everyCodeTaken || codes.containsKey(code));

  @override
  void createUser(UserProfile profile) {
    writes.add('user');
    user = profile;
  }

  @override
  void updateLanguage(String language) => writes.add('language $language');

  @override
  void createPublicProfile(PublicProfile profile) {
    writes.add('publicProfile');
    publicProfile = profile;
  }

  @override
  void createFriendCode(FriendCodeEntry entry) {
    writes.add('friendCode');
    codes[entry.code] = entry;
  }
}

Future<void> ensure(
  MemoryTransaction transaction, {
  String? name = 'Ana',
  String language = 'es',
  int seed = 1,
}) => ensureProfileDocuments(
  transaction,
  uid: 'u1',
  accountName: name,
  language: language,
  now: DateTime.utc(2026, 11, 28),
  codes: FriendCodeGenerator(Random(seed)),
);

const _user = UserProfile(displayName: 'Stored', language: 'es', totalXp: 90);
const _public = PublicProfile(
  displayName: 'Stored',
  friendCode: 'ABCD2345',
  weekId: '2026-W40',
  weeklyXp: 50,
);

void main() {
  test('a new account gets the three documents', () async {
    final transaction = MemoryTransaction();
    await ensure(transaction, name: '  Ana ');

    expect(transaction.writes, ['user', 'publicProfile', 'friendCode']);
    expect(transaction.user!.displayName, 'Ana');
    expect(transaction.user!.language, 'es');
    expect(transaction.user!.totalXp, 0);
    final profile = transaction.publicProfile!;
    expect(profile.weekId, '2026-W48');
    expect(profile.weeklyXp, 0);
    final entry = transaction.codes[profile.friendCode]!;
    expect((entry.uid, entry.displayName), ('u1', 'Ana'));
  });

  test('a complete profile is left alone', () async {
    final transaction = MemoryTransaction()
      ..user = _user
      ..publicProfile = _public
      ..codes['ABCD2345'] = const FriendCodeEntry(
        code: 'ABCD2345',
        uid: 'u1',
        displayName: 'Stored',
      );
    await ensure(transaction);

    expect(transaction.writes, isEmpty);

    await ensure(transaction, language: 'en');
    expect(transaction.writes, ['language en']);
  });

  test('repairs a missing public profile with the stored name', () async {
    final transaction = MemoryTransaction()..user = _user;
    await ensure(transaction, name: 'Different');

    expect(transaction.writes, ['publicProfile', 'friendCode']);
    expect(transaction.publicProfile!.displayName, 'Stored');
  });

  test('repairs a missing user without changing the public one', () async {
    final transaction = MemoryTransaction()
      ..publicProfile = _public
      ..codes['ABCD2345'] = const FriendCodeEntry(
        code: 'ABCD2345',
        uid: 'u1',
        displayName: 'Stored',
      );
    await ensure(transaction, name: null);

    expect(transaction.writes, ['user']);
    expect(transaction.user!.displayName, 'Stored');
  });

  test('repairs a missing code entry with the same code', () async {
    final transaction = MemoryTransaction()
      ..user = _user
      ..publicProfile = _public;
    await ensure(transaction);

    expect(transaction.writes, ['friendCode']);
    expect(transaction.codes['ABCD2345']!.displayName, 'Stored');
  });

  for (final (reason, name) in [
    ('missing', null),
    ('too short', 'A'),
    ('too long', 'a' * 40),
  ]) {
    test('generates a name when the account name is $reason', () async {
      final transaction = MemoryTransaction();
      await ensure(transaction, name: name);

      final generated = transaction.user!.displayName;
      expect(generated, matches(r'^Player-[2-9A-HJKMNP-Z]{4}$'));
      expect(transaction.publicProfile!.displayName, generated);
      // The name must not give away the friend code.
      expect(
        transaction.publicProfile!.friendCode,
        isNot(startsWith(generated.substring(7))),
      );
    });
  }

  test('never takes a code that is already used', () async {
    final first = FriendCodeGenerator(Random(1)).next();
    final transaction = MemoryTransaction()
      ..codes[first] = FriendCodeEntry(
        code: first,
        uid: 'someone',
        displayName: 'Other',
      );
    await ensure(transaction);

    expect(transaction.publicProfile!.friendCode, isNot(first));
    expect(transaction.codes[first]!.uid, 'someone');
  });

  test('gives up without writing if no free code is found', () async {
    final transaction = MemoryTransaction()..everyCodeTaken = true;

    await expectLater(ensure(transaction), throwsA(isA<DataException>()));
    expect(transaction.writes, isEmpty);
  });

  test('friend codes use only unambiguous characters', () {
    final generator = FriendCodeGenerator(Random(7));
    final codes = {for (var i = 0; i < 500; i++) generator.next()};

    expect(codes, hasLength(500));
    for (final code in codes) {
      expect(code, matches(r'^[2-9A-HJKMNP-Z]{8}$'));
    }
    expect(FriendCodeGenerator.alphabet, isNot(matches('[01OIL]')));
  });
}
