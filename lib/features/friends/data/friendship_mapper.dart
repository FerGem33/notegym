import 'package:final_proyect/features/friends/domain/friendship.dart';

/// Document shapes. Keep in step with firestore.rules; the contract test in
/// test/features/friends and firebase-tests share fixtures/friend_request.json.

/// [now] is the server timestamp sentinel.
Map<String, Object> friendRequestData(
  Friendship request, {
  required Object now,
}) => {
  'members': request.members,
  'requestedBy': request.requestedBy,
  'status': request.status.name,
  'names': request.names,
  'createdAt': now,
  'updatedAt': now,
};

Map<String, Object> acceptData({required Object now}) => {
  'status': FriendshipStatus.accepted.name,
  'updatedAt': now,
};

/// [id] must match the members. Throws a [FormatException] otherwise.
Friendship friendshipFromMap(String id, Map<String, dynamic> data) {
  final members = data['members'];
  final requestedBy = data['requestedBy'];
  final status = FriendshipStatus.values.asNameMap()[data['status']];
  final names = data['names'];
  if (members is! List ||
      members.length != 2 ||
      members.any((member) => member is! String) ||
      members[0] == members[1] ||
      friendshipId(members[0] as String, members[1] as String) != id ||
      !members.contains(requestedBy) ||
      status == null ||
      names is! Map ||
      members.any((member) => names[member] is! String)) {
    throw const FormatException('Invalid friendship');
  }
  return Friendship(
    members: List<String>.from(members),
    requestedBy: requestedBy as String,
    status: status,
    names: {for (final member in members) member as String: names[member]},
  );
}
