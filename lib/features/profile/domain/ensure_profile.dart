import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/auth/domain/validators.dart';
import 'package:final_proyect/features/profile/domain/friend_code.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/date_keys.dart';

/// One atomic read-then-write on a user's profile documents. As in Firestore,
/// every read must happen before the first write.
abstract interface class ProfileTransaction {
  Future<UserProfile?> readUser();
  Future<PublicProfile?> readPublicProfile();
  Future<bool> friendCodeExists(String code);

  void createUser(UserProfile profile);
  void updateLanguage(String language);
  void createPublicProfile(PublicProfile profile);
  void createFriendCode(FriendCodeEntry entry);
}

const _codeAttempts = 5;
const _fallbackPrefix = 'Player-';

/// Creates whichever of the three profile documents are missing, and keeps the
/// stored language current. Existing progress is never rewritten.
///
/// [accountName] is the name from the sign-in account. If no stored profile has
/// a name and this one is missing or invalid, a generated name is used.
Future<void> ensureProfileDocuments(
  ProfileTransaction transaction, {
  required String uid,
  required String? accountName,
  required String language,
  required DateTime now,
  required FriendCodeGenerator codes,
}) async {
  final user = await transaction.readUser();
  final publicProfile = await transaction.readPublicProfile();

  final String name =
      user?.displayName ??
      publicProfile?.displayName ??
      (accountName != null && AuthValidators.displayName(accountName) == null
          ? accountName.trim()
          : '$_fallbackPrefix${codes.next(4)}');

  String? newCode;
  var codeEntryMissing = false;
  if (publicProfile == null) {
    for (var i = 0; i < _codeAttempts && newCode == null; i++) {
      final candidate = codes.next();
      if (!await transaction.friendCodeExists(candidate)) newCode = candidate;
    }
    if (newCode == null) throw const DataException(DataFailure.unknown);
  } else {
    codeEntryMissing = !await transaction.friendCodeExists(
      publicProfile.friendCode,
    );
  }

  // Writes start here.
  if (user == null) {
    transaction.createUser(UserProfile(displayName: name, language: language));
  } else if (user.language != language) {
    transaction.updateLanguage(language);
  }

  if (publicProfile == null) {
    transaction.createPublicProfile(
      PublicProfile(
        displayName: name,
        friendCode: newCode!,
        weekId: weekId(now),
      ),
    );
    transaction.createFriendCode(
      FriendCodeEntry(code: newCode, uid: uid, displayName: name),
    );
  } else if (codeEntryMissing) {
    transaction.createFriendCode(
      FriendCodeEntry(
        code: publicProfile.friendCode,
        uid: uid,
        // The rules require the same name as in the public profile.
        displayName: publicProfile.displayName,
      ),
    );
  }
}
