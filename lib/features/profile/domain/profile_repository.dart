import 'package:final_proyect/features/profile/domain/profile_models.dart';

/// Methods and streams report errors as a `DataException`.
abstract interface class ProfileRepository {
  /// Creates missing profile documents; see `ensureProfileDocuments`. Needs a
  /// connection, so it never overwrites a profile it couldn't check.
  Future<void> ensureProfile({
    required String uid,
    required String? accountName,
    required String language,
  });

  /// Live updates; null if the document doesn't exist.
  Stream<UserProfile?> watchUser(String uid);

  Stream<PublicProfile?> watchPublicProfile(String uid);
}
