import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/data/firestore_errors.dart';
import 'package:final_proyect/features/profile/domain/delete_account.dart';

class FirestoreAccountDataStore implements AccountDataStore {
  FirestoreAccountDataStore(this._firestore);

  final FirebaseFirestore _firestore;

  /// A batch takes at most 500 writes.
  static const _batchSize = 400;

  static const _fromServer = GetOptions(source: Source.server);

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection('users').doc(uid);

  DocumentReference<Map<String, dynamic>> _publicProfile(String uid) =>
      _firestore.collection('publicProfiles').doc(uid);

  DocumentReference<Map<String, dynamic>> _friendCode(String code) =>
      _firestore.collection('friendCodes').doc(code);

  CollectionReference<Map<String, dynamic>> _skillStats(String uid) =>
      _user(uid).collection('skillStats');

  @override
  Future<String?> profileFriendCode(String uid) => _request(() async {
    final data = (await _publicProfile(uid).get(_fromServer)).data();
    final code = data?['friendCode'];
    return code is String ? code : null;
  });

  @override
  Future<bool> ownsFriendCode(String uid, String code) => _request(
    () async =>
        (await _friendCode(code).get(_fromServer)).data()?['uid'] == uid,
  );

  @override
  Future<void> deleteFriendCode(String code) =>
      _request(() => _friendCode(code).delete());

  @override
  Future<List<String>> friendshipIds(String uid) => _request(() async {
    final snapshot = await _firestore
        .collection('friendships')
        .where('members', arrayContains: uid)
        .get(_fromServer);
    return [for (final doc in snapshot.docs) doc.id];
  });

  @override
  Future<void> deleteFriendship(String friendshipId) => _request(
    () => _firestore.collection('friendships').doc(friendshipId).delete(),
  );

  @override
  Future<List<String>> skillIds(String uid) => _request(() async {
    final snapshot = await _skillStats(uid).get(_fromServer);
    return [for (final doc in snapshot.docs) doc.id];
  });

  @override
  Future<void> deleteSkillStats(String uid, List<String> skillIds) async {
    for (var start = 0; start < skillIds.length; start += _batchSize) {
      final batch = _firestore.batch();
      for (final id in skillIds.skip(start).take(_batchSize)) {
        batch.delete(_skillStats(uid).doc(id));
      }
      await _request(batch.commit);
    }
  }

  @override
  Future<void> deletePublicProfile(String uid) =>
      _request(() => _publicProfile(uid).delete());

  @override
  Future<void> deleteUser(String uid) => _request(() => _user(uid).delete());

  @override
  Future<void> clearLocalCopy() => _request(() async {
    // The cache can only be cleared while the database is stopped. Its next
    // use starts it again.
    await _firestore.terminate();
    await _firestore.clearPersistence();
  });

  /// A write only completes once the server answers, so offline it would wait
  /// forever.
  Future<T> _request<T>(Future<T> Function() action) =>
      guardData(() => action().timeout(serverTimeout));
}
