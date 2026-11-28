import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/data/firestore_errors.dart';
import 'package:final_proyect/features/profile/data/profile_mappers.dart';
import 'package:final_proyect/features/profile/domain/ensure_profile.dart';
import 'package:final_proyect/features/profile/domain/friend_code.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/profile/domain/profile_repository.dart';

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(
    this._firestore, {
    this.clock = DateTime.now,
    FriendCodeGenerator? codes,
  }) : _codes = codes ?? FriendCodeGenerator();

  final FirebaseFirestore _firestore;
  final DateTime Function() clock;
  final FriendCodeGenerator _codes;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection('users').doc(uid);

  DocumentReference<Map<String, dynamic>> _publicProfile(String uid) =>
      _firestore.collection('publicProfiles').doc(uid);

  @override
  Future<void> ensureProfile({
    required String uid,
    required String? accountName,
    required String language,
  }) => guardData(
    // A transaction reads from the server and fails when offline.
    () => _firestore.runTransaction(
      (transaction) => ensureProfileDocuments(
        _FirestoreProfileTransaction(
          transaction,
          user: _user(uid),
          publicProfile: _publicProfile(uid),
          friendCodes: _firestore.collection('friendCodes'),
        ),
        uid: uid,
        accountName: accountName,
        language: language,
        now: clock(),
        codes: _codes,
      ),
    ),
  );

  @override
  Stream<UserProfile?> watchUser(String uid) =>
      _watch(_user(uid), userProfileFromMap);

  @override
  Stream<PublicProfile?> watchPublicProfile(String uid) =>
      _watch(_publicProfile(uid), publicProfileFromMap);

  Stream<T?> _watch<T>(
    DocumentReference<Map<String, dynamic>> document,
    T Function(Map<String, dynamic>) convert,
  ) => document
      .snapshots()
      .map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : convert(data);
      })
      .handleError((Object error) => throw toDataException(error));
}

class _FirestoreProfileTransaction implements ProfileTransaction {
  _FirestoreProfileTransaction(
    this._transaction, {
    required this.user,
    required this.publicProfile,
    required this.friendCodes,
  });

  final Transaction _transaction;
  final DocumentReference<Map<String, dynamic>> user;
  final DocumentReference<Map<String, dynamic>> publicProfile;
  final CollectionReference<Map<String, dynamic>> friendCodes;

  @override
  Future<UserProfile?> readUser() async {
    final data = (await _transaction.get(user)).data();
    return data == null ? null : userProfileFromMap(data);
  }

  @override
  Future<PublicProfile?> readPublicProfile() async {
    final data = (await _transaction.get(publicProfile)).data();
    return data == null ? null : publicProfileFromMap(data);
  }

  @override
  Future<bool> friendCodeExists(String code) async =>
      (await _transaction.get(friendCodes.doc(code))).exists;

  @override
  void createUser(UserProfile profile) => _transaction.set(
    user,
    newUserData(profile, createdAt: FieldValue.serverTimestamp()),
  );

  @override
  void updateLanguage(String language) =>
      _transaction.update(user, {'language': language});

  @override
  void createPublicProfile(PublicProfile profile) =>
      _transaction.set(publicProfile, publicProfileData(profile));

  @override
  void createFriendCode(FriendCodeEntry entry) =>
      _transaction.set(friendCodes.doc(entry.code), friendCodeData(entry));
}
