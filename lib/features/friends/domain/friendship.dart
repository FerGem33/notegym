/// Friendships and friend requests. No Firebase or Flutter here.
library;

import 'package:final_proyect/features/profile/domain/friend_code.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';

/// Enforced by the app only: the rules can't count documents.
const maxFriendships = 30;

/// Both IDs, sorted and joined, as firestore.rules requires.
String friendshipId(String a, String b) =>
    a.compareTo(b) < 0 ? '${a}_$b' : '${b}_$a';

enum FriendshipStatus { pending, accepted }

/// `friendships/{pairId}`.
class Friendship {
  const Friendship({
    required this.members,
    required this.requestedBy,
    required this.status,
    required this.names,
  });

  /// A new request from one user to another.
  factory Friendship.request({
    required String fromUid,
    required String fromName,
    required String toUid,
    required String toName,
  }) => Friendship(
    members: [fromUid, toUid]..sort(),
    requestedBy: fromUid,
    status: FriendshipStatus.pending,
    names: {fromUid: fromName, toUid: toName},
  );

  /// Two user IDs, sorted.
  final List<String> members;
  final String requestedBy;
  final FriendshipStatus status;

  /// User ID to display name.
  final Map<String, String> names;

  String get id => friendshipId(members[0], members[1]);

  String otherId(String uid) => members.firstWhere((member) => member != uid);

  String otherName(String uid) => names[otherId(uid)]!;
}

/// The signed-in user's friendships, grouped as the screen shows them.
class FriendList {
  const FriendList({
    required this.uid,
    this.all = const [],
    this.isFromCache = false,
  });

  final String uid;
  final List<Friendship> all;

  /// True while only the phone's copy is known.
  final bool isFromCache;

  /// An empty copy from the phone doesn't prove there are no friendships.
  bool get isUnconfirmed => isFromCache && all.isEmpty;

  List<Friendship> get friends => _where(FriendshipStatus.accepted);

  /// Requests waiting for this user's answer.
  List<Friendship> get incoming =>
      _where(FriendshipStatus.pending)
          .where((friendship) => friendship.requestedBy != uid)
          .toList();

  /// Requests this user sent.
  List<Friendship> get outgoing =>
      _where(FriendshipStatus.pending)
          .where((friendship) => friendship.requestedBy == uid)
          .toList();

  /// Incoming requests don't count, so others can't fill the limit.
  bool get canRequest => friends.length + outgoing.length < maxFriendships;

  bool get canAccept => friends.length < maxFriendships;

  Friendship? withUser(String other) {
    for (final friendship in all) {
      if (friendship.members.contains(other)) return friendship;
    }
    return null;
  }

  /// Sorted by the other user's name.
  List<Friendship> _where(FriendshipStatus status) =>
      all.where((friendship) => friendship.status == status).toList()
        ..sort((a, b) {
          final byName = a
              .otherName(uid)
              .toLowerCase()
              .compareTo(b.otherName(uid).toLowerCase());
          return byName != 0 ? byName : a.id.compareTo(b.id);
        });
}

/// Why a friend action didn't happen.
enum FriendError {
  invalidCode,
  ownCode,
  codeNotFound,
  alreadyFriends,
  alreadySent,

  /// The other user already asked: accept that request instead.
  alreadyReceived,
  limitReached,

  /// The user's own profile or friend list isn't loaded.
  notReady,

  /// The server refused, most likely because something changed meanwhile.
  rejected,
  network,
  unknown,
}

abstract final class FriendCodes {
  static final _valid = RegExp(
    '^[${FriendCodeGenerator.alphabet}]{${FriendCodeGenerator.length}}\$',
  );

  /// What the user typed, without spaces or hyphens and in capitals.
  static String normalize(String input) =>
      input.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  static bool isValid(String normalized) => _valid.hasMatch(normalized);
}

/// Checks that need no server: the code's form, the user's own code and the
/// limit.
FriendError? checkCode(
  String code, {
  required PublicProfile ownProfile,
  required FriendList list,
}) {
  if (!FriendCodes.isValid(code)) return FriendError.invalidCode;
  if (code == ownProfile.friendCode) return FriendError.ownCode;
  if (!list.canRequest) return FriendError.limitReached;
  return null;
}

/// Checks who a code belongs to against the current list.
FriendError? checkRecipient(String uid, {required FriendList list}) {
  if (uid == list.uid) return FriendError.ownCode;
  final existing = list.withUser(uid);
  if (existing == null) return null;
  if (existing.status == FriendshipStatus.accepted) {
    return FriendError.alreadyFriends;
  }
  return existing.requestedBy == list.uid
      ? FriendError.alreadySent
      : FriendError.alreadyReceived;
}
