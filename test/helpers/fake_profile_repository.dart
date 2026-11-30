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

  /// Other users' public profiles. Anyone not here gets [publicProfile].
  final others = <String, PublicProfile?>{};

  /// Users whose public profile the rules would refuse.
  final denied = <String>{};

  /// Every user whose public profile was listened to.
  final watched = <String>[];

  final _publicUpdates =
      StreamController<({String uid, PublicProfile? profile})>.broadcast();

  /// Changes another user's profile as a live listener reports it.
  void emitOther(String uid, PublicProfile? changed) {
    others[uid] = changed;
    _publicUpdates.add((uid: uid, profile: changed));
  }

  @override
  Stream<PublicProfile?> watchPublicProfile(String uid) {
    watched.add(uid);
    if (watchFails || denied.contains(uid)) {
      return Stream.error(const DataException(DataFailure.permissionDenied));
    }
    final live = StreamController<PublicProfile?>()
      ..add(others.containsKey(uid) ? others[uid] : publicProfile);
    final updates = _publicUpdates.stream
        .where((update) => update.uid == uid)
        .listen((update) => live.add(update.profile));
    live.onCancel = updates.cancel;
    return live.stream;
  }
}
