/// Removing a user's stored data, before their account is deleted.
library;

/// What account deletion needs from the database. Reads must come from the
/// server and writes complete only once it has accepted them, so nothing is
/// skipped because of an outdated copy on the phone. Methods throw a
/// `DataException`.
abstract interface class AccountDataStore {
  /// The code in the user's public profile; null if there is no profile.
  Future<String?> profileFriendCode(String uid);

  /// Whether [code] exists and belongs to [uid].
  Future<bool> ownsFriendCode(String uid, String code);
  Future<void> deleteFriendCode(String code);

  Future<List<String>> friendshipIds(String uid);
  Future<void> deleteFriendship(String friendshipId);

  Future<List<String>> skillIds(String uid);
  Future<void> deleteSkillStats(String uid, List<String> skillIds);

  Future<void> deletePublicProfile(String uid);

  /// Succeeds even if the document is already gone.
  Future<void> deleteUser(String uid);

  /// Erases the database's offline copy on the phone, including anything still
  /// waiting to sync. Only for after the account is gone.
  Future<void> clearLocalCopy();
}

/// Deletes everything docs/DATA_MODEL.md lists for [uid]. It isn't atomic, so
/// it can run again after any failure: it only deletes what is still there,
/// because the rules deny deleting a missing document.
Future<void> deleteAccountData(AccountDataStore store, String uid) async {
  final code = await store.profileFriendCode(uid);

  // The code goes first: without it the rules accept no new friend request,
  // so none can appear after the friendships are deleted.
  if (code != null && await store.ownsFriendCode(uid, code)) {
    await store.deleteFriendCode(code);
  }

  for (final id in await store.friendshipIds(uid)) {
    await store.deleteFriendship(id);
  }

  final skills = await store.skillIds(uid);
  if (skills.isNotEmpty) await store.deleteSkillStats(uid, skills);

  // The code is still known from the profile, so it goes after the code.
  if (code != null) await store.deletePublicProfile(uid);
  await store.deleteUser(uid);
}
