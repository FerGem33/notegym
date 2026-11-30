import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';

/// Methods and streams report errors as a `DataException`. Every change needs
/// a connection: it completes only once the server has accepted it.
abstract interface class FriendsRepository {
  /// Live friendships that include [uid].
  Stream<FriendList> watch(String uid);

  /// Asks the server who [code] belongs to; null if nobody.
  Future<FriendCodeEntry?> findCode(String code);

  Future<void> sendRequest(Friendship request);

  /// Only the recipient may.
  Future<void> accept(String friendshipId);

  /// Declines, cancels or removes.
  Future<void> delete(String friendshipId);
}
