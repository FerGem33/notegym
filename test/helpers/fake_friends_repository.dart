import 'dart:async';

import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/friends/domain/friends_repository.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';

/// Keeps friendships in memory and reports changes like a live listener.
class FakeFriendsRepository implements FriendsRepository {
  final friendships = <String, Friendship>{};

  /// Friend codes the server knows.
  final codes = <String, FriendCodeEntry>{};

  /// Thrown by the next requests while set.
  DataFailure? failure;
  bool watchFails = false;
  bool isFromCache = false;

  /// Holds requests open until completed.
  Completer<void>? gate;

  final calls = <String>[];
  final _changes = StreamController<void>.broadcast();

  void add(Friendship friendship) {
    friendships[friendship.id] = friendship;
    _changes.add(null);
  }

  void remove(String id) {
    friendships.remove(id);
    _changes.add(null);
  }

  void addCode(String code, String uid, String name) =>
      codes[code] = FriendCodeEntry(code: code, uid: uid, displayName: name);

  FriendList _list(String uid) => FriendList(
    uid: uid,
    all: [
      for (final friendship in friendships.values)
        if (friendship.members.contains(uid)) friendship,
    ],
    isFromCache: isFromCache,
  );

  @override
  Stream<FriendList> watch(String uid) {
    if (watchFails) {
      return Stream.error(const DataException(DataFailure.unknown));
    }
    final live = StreamController<FriendList>()..add(_list(uid));
    final updates = _changes.stream.listen((_) => live.add(_list(uid)));
    live.onCancel = updates.cancel;
    return live.stream;
  }

  Future<void> _request(String call) async {
    calls.add(call);
    await gate?.future;
    if (failure case final failure?) throw DataException(failure);
  }

  @override
  Future<FriendCodeEntry?> findCode(String code) async {
    await _request('find $code');
    return codes[code];
  }

  @override
  Future<void> sendRequest(Friendship request) async {
    await _request('send ${request.id}');
    add(request);
  }

  @override
  Future<void> accept(String friendshipId) async {
    await _request('accept $friendshipId');
    final current = friendships[friendshipId]!;
    add(
      Friendship(
        members: current.members,
        requestedBy: current.requestedBy,
        status: FriendshipStatus.accepted,
        names: current.names,
      ),
    );
  }

  @override
  Future<void> delete(String friendshipId) async {
    await _request('delete $friendshipId');
    remove(friendshipId);
  }
}

/// A friendship between the test user (`1`) and another one.
Friendship friendshipWith(
  String uid,
  String name, {
  FriendshipStatus status = FriendshipStatus.accepted,
  bool incoming = false,
}) => Friendship(
  members: ['1', uid]..sort(),
  requestedBy: incoming ? uid : '1',
  status: status,
  names: {'1': 'Ana', uid: name},
);
