import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/friends/data/firestore_friends_repository.dart';
import 'package:final_proyect/features/friends/domain/friends_repository.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/friends/domain/ranking.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:final_proyect/features/progress/domain/progress_status.dart';
import 'package:final_proyect/features/progress/presentation/now_provider.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final friendsRepositoryProvider = Provider<FriendsRepository>(
  (ref) => FirestoreFriendsRepository(FirebaseFirestore.instance),
);

/// The signed-in user's friendships, live.
final friendListProvider = StreamProvider.autoDispose<FriendList>((ref) {
  final uid = ref.watch(sessionProvider.select((session) => session.value?.id));
  if (uid == null) return const Stream.empty();
  return ref.watch(friendsRepositoryProvider).watch(uid);
}, retry: (retryCount, error) => null);

/// One friend's public profile, live. The rules allow it only while the
/// friendship is accepted.
final friendProfileProvider = StreamProvider.autoDispose
    .family<PublicProfile?, String>(
      (ref, uid) =>
          ref.watch(profileRepositoryProvider).watchPublicProfile(uid),
      retry: (retryCount, error) => null,
    );

/// This week's ranking of the user and their accepted friends, with one live
/// listener each. Null until the user's own profile and friends are known.
final rankingProvider = Provider.autoDispose<List<RankingEntry>?>((ref) {
  final list = ref.watch(friendListProvider).value;
  final own = ref.watch(publicProgressProvider).value;
  if (list == null || own == null) return null;
  final now = ref.watch(nowProvider);

  return rankEntries([
    RankingEntry(
      uid: list.uid,
      name: own.displayName,
      weeklyXp: xpThisWeek(own, now),
      isMe: true,
    ),
    for (final friendship in list.friends)
      _friendEntry(
        uid: friendship.otherId(list.uid),
        name: friendship.otherName(list.uid),
        profile: ref.watch(friendProfileProvider(friendship.otherId(list.uid))),
        now: now,
      ),
  ]);
});

RankingEntry _friendEntry({
  required String uid,
  required String name,
  required AsyncValue<PublicProfile?> profile,
  required DateTime now,
}) {
  final data = profile.hasError ? null : profile.value;
  return RankingEntry(
    uid: uid,
    name: name,
    // A week that isn't the current one counts as 0.
    weeklyXp: data == null ? null : xpThisWeek(data, now),
    isLoading: profile.isLoading && !profile.hasValue && !profile.hasError,
  );
}

FriendError _friendError(DataException error) => switch (error.failure) {
  DataFailure.network => FriendError.network,
  DataFailure.permissionDenied => FriendError.rejected,
  _ => FriendError.unknown,
};

final friendActionsProvider = Provider<FriendActions>(FriendActions.new);

/// Sending and answering requests. Each method reports why nothing changed, or
/// null on success; the live list then shows the change.
class FriendActions {
  FriendActions(this._ref);

  final Ref _ref;

  FriendsRepository get _repository => _ref.read(friendsRepositoryProvider);

  /// [recipient] is set when the request was sent.
  Future<({FriendError? error, String? recipient})> sendRequest(
    String input,
  ) async {
    ({FriendError? error, String? recipient}) failed(FriendError error) =>
        (error: error, recipient: null);

    final code = FriendCodes.normalize(input);
    if (!FriendCodes.isValid(code)) return failed(FriendError.invalidCode);
    final list = _ref.read(friendListProvider).value;
    final own = _ref.read(publicProgressProvider).value;
    if (list == null || own == null) return failed(FriendError.notReady);
    final early = checkCode(code, ownProfile: own, list: list);
    if (early != null) return failed(early);

    final repository = _repository;
    try {
      final entry = await repository.findCode(code);
      if (entry == null) return failed(FriendError.codeNotFound);
      final problem = checkRecipient(entry.uid, list: list);
      if (problem != null) return failed(problem);
      await repository.sendRequest(
        Friendship.request(
          fromUid: list.uid,
          // The rules require the name in the user's public profile.
          fromName: own.displayName,
          toUid: entry.uid,
          toName: entry.displayName,
        ),
      );
      return (error: null, recipient: entry.displayName);
    } on DataException catch (error) {
      return failed(_friendError(error));
    }
  }

  Future<FriendError?> accept(Friendship friendship) async {
    final list = _ref.read(friendListProvider).value;
    if (list == null) return FriendError.notReady;
    if (!list.canAccept) return FriendError.limitReached;
    return _attempt(() => _repository.accept(friendship.id));
  }

  /// Declines, cancels or removes.
  Future<FriendError?> delete(Friendship friendship) =>
      _attempt(() => _repository.delete(friendship.id));

  Future<FriendError?> _attempt(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on DataException catch (error) {
      return _friendError(error);
    }
  }
}
