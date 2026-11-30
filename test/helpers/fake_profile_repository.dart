import 'dart:async';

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

  final _userUpdates = StreamController<UserProfile?>.broadcast();

  /// Changes the profile the way a live listener reports it.
  void emitUser(UserProfile? changed) {
    user = changed;
    _userUpdates.add(changed);
  }

  @override
  Stream<UserProfile?> watchUser(String uid) {
    if (watchFails) {
      return Stream.error(const DataException(DataFailure.unknown));
    }
    final live = StreamController<UserProfile?>()..add(user);
    final updates = _userUpdates.stream.listen(live.add);
    live.onCancel = updates.cancel;
    return live.stream;
  }

  @override
  Stream<PublicProfile?> watchPublicProfile(String uid) => watchFails
      ? Stream.error(const DataException(DataFailure.unknown))
      : Stream.value(publicProfile);
}
