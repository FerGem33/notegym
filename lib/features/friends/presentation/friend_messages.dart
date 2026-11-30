import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/profile/domain/friend_code.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

extension FriendMessages on AppLocalizations {
  String friendErrorMessage(FriendError error) => switch (error) {
    FriendError.invalidCode => friendErrorCodeFormat(
      FriendCodeGenerator.length,
    ),
    FriendError.ownCode => friendErrorOwnCode,
    FriendError.codeNotFound => friendErrorNotFound,
    FriendError.alreadyFriends => friendErrorAlreadyFriends,
    FriendError.alreadySent => friendErrorAlreadySent,
    FriendError.alreadyReceived => friendErrorAlreadyReceived,
    FriendError.limitReached => friendErrorLimit(maxFriendships),
    FriendError.notReady => friendErrorNotReady,
    FriendError.rejected => friendErrorRejected,
    FriendError.network => errorNetwork,
    FriendError.unknown => errorUnknown,
  };
}
