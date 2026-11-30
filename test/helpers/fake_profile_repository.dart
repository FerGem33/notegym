import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/profile/domain/profile_repository.dart';

class FakeProfileRepository implements ProfileRepository {
  /// Thrown by [ensureProfile] while set.
  DataFailure? failure;

  /// One `uid name language` entry per [ensureProfile] call.
  final calls = <String>[];

  @override
  Future<void> ensureProfile({
    required String uid,
    required String? accountName,
    required String language,
  }) async {
    calls.add('$uid $accountName $language');
    if (failure case final failure?) throw DataException(failure);
  }

  /// What the live streams deliver.
  UserProfile? user;
  PublicProfile? publicProfile;
  bool watchFails = false;

  @override
  Stream<UserProfile?> watchUser(String uid) => watchFails
      ? Stream.error(const DataException(DataFailure.unknown))
      : Stream.value(user);

  @override
  Stream<PublicProfile?> watchPublicProfile(String uid) => watchFails
      ? Stream.error(const DataException(DataFailure.unknown))
      : Stream.value(publicProfile);
}
