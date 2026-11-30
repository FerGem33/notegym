import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/data/firestore_errors.dart';
import 'package:final_proyect/features/friends/data/friendship_mapper.dart';
import 'package:final_proyect/features/friends/domain/friends_repository.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';

/// Changes use transactions, which fail without a connection instead of
/// waiting in a queue, and show nothing until the server has accepted them.
class FirestoreFriendsRepository implements FriendsRepository {
  FirestoreFriendsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _friendships =>
      _firestore.collection('friendships');

  @override
  Stream<FriendList> watch(String uid) => _friendships
      .where('members', arrayContains: uid)
      // Also reports when the phone's copy is confirmed by the server.
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => FriendList(
          uid: uid,
          all: [
            for (final doc in snapshot.docs)
              friendshipFromMap(doc.id, doc.data()),
          ],
          isFromCache: snapshot.metadata.isFromCache,
        ),
      )
      .handleError((Object error) => throw toDataException(error));

  @override
  Future<FriendCodeEntry?> findCode(String code) => guardData(() async {
    final data =
        (await _firestore
                .collection('friendCodes')
                .doc(code)
                // The phone's copy could belong to a deleted account.
                .get(const GetOptions(source: Source.server))
                .timeout(serverTimeout))
            .data();
    if (data == null) return null;
    final uid = data['uid'];
    final name = data['displayName'];
    if (uid is! String || name is! String) {
      throw const FormatException('Invalid friend code');
    }
    return FriendCodeEntry(code: code, uid: uid, displayName: name);
  });

  @override
  Future<void> sendRequest(Friendship request) => _inTransaction(
    // If it already exists, this counts as an update, which the rules deny.
    (transaction) => transaction.set(
      _friendships.doc(request.id),
      friendRequestData(request, now: FieldValue.serverTimestamp()),
    ),
  );

  @override
  Future<void> accept(String friendshipId) => _inTransaction(
    (transaction) => transaction.update(
      _friendships.doc(friendshipId),
      acceptData(now: FieldValue.serverTimestamp()),
    ),
  );

  @override
  Future<void> delete(String friendshipId) => _inTransaction(
    (transaction) => transaction.delete(_friendships.doc(friendshipId)),
  );

  Future<void> _inTransaction(void Function(Transaction) write) => guardData(
    () => _firestore
        .runTransaction((transaction) async => write(transaction))
        .timeout(serverTimeout),
  );
}
