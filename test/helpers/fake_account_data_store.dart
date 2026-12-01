import 'dart:async';

import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/profile/domain/delete_account.dart';

/// A user's documents in memory. Like the rules, it refuses to delete a
/// missing friend code, friendship or public profile, and to delete the public
/// profile while the code still exists.
class FakeAccountDataStore implements AccountDataStore {
  FakeAccountDataStore({this.uid = '1'}) {
    documents.addAll({
      'users/$uid',
      'users/$uid/skillStats/chord_maj',
      'users/$uid/skillStats/interval_M3',
      'publicProfiles/$uid',
      'friendCodes/ABCD2345',
      'friendships/1_2',
      'friendships/0_1',
    });
  }

  final String uid;
  final documents = <String>{};

  /// Who owns the code in the profile.
  late String codeOwner = uid;

  /// Each successful delete, in order.
  final deleted = <String>[];

  /// Fails with a network error once this many deletes have succeeded.
  int? failAfter;

  /// Holds the deletion before its last step until completed.
  Completer<void>? gate;

  /// How many times the offline copy was cleared.
  int localCopyClears = 0;
  bool failClear = false;

  @override
  Future<void> clearLocalCopy() async {
    if (failClear) throw const DataException(DataFailure.unknown);
    localCopyClears++;
  }

  void _delete(String path, {bool mustExist = true}) {
    if (failAfter != null && deleted.length >= failAfter!) {
      throw const DataException(DataFailure.network);
    }
    if (mustExist && !documents.contains(path)) {
      throw const DataException(DataFailure.permissionDenied);
    }
    documents.remove(path);
    deleted.add(path);
  }

  List<String> _ids(String prefix) => [
    for (final path in documents)
      if (path.startsWith(prefix)) path.substring(prefix.length),
  ];

  @override
  Future<String?> profileFriendCode(String uid) async =>
      documents.contains('publicProfiles/$uid') ? 'ABCD2345' : null;

  @override
  Future<bool> ownsFriendCode(String uid, String code) async =>
      documents.contains('friendCodes/$code') && codeOwner == uid;

  @override
  Future<void> deleteFriendCode(String code) async =>
      _delete('friendCodes/$code');

  @override
  Future<List<String>> friendshipIds(String uid) async => _ids('friendships/');

  @override
  Future<void> deleteFriendship(String friendshipId) async =>
      _delete('friendships/$friendshipId');

  @override
  Future<List<String>> skillIds(String uid) async =>
      _ids('users/$uid/skillStats/');

  @override
  Future<void> deleteSkillStats(String uid, List<String> skillIds) async {
    for (final id in skillIds) {
      _delete('users/$uid/skillStats/$id', mustExist: false);
    }
  }

  @override
  Future<void> deletePublicProfile(String uid) async {
    if (documents.contains('friendCodes/ABCD2345') && codeOwner == uid) {
      throw const DataException(DataFailure.permissionDenied);
    }
    _delete('publicProfiles/$uid');
  }

  @override
  Future<void> deleteUser(String uid) async {
    await gate?.future;
    _delete('users/$uid', mustExist: false);
  }
}
