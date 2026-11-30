import 'dart:async';

import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_friends_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/pump_app.dart';

// The default test clock, 2026-11-28, is in week 48.
PublicProfile _public(
  String name,
  int xp, {
  String week = '2026-W48',
  String code = 'WXYZ6789',
}) => PublicProfile(
  displayName: name,
  friendCode: code,
  weekId: week,
  weeklyXp: xp,
);

FakeProfileRepository _profiles({int xp = 20, String week = '2026-W48'}) =>
    FakeProfileRepository()
      ..user = emptyUser
      ..publicProfile = _public('Ana', xp, week: week, code: 'ABCD2345');

Friendship _requestFrom(String uid, String name) =>
    friendshipWith(uid, name, status: FriendshipStatus.pending, incoming: true);

Future<void> _open(
  WidgetTester tester, {
  required FakeFriendsRepository friends,
  FakeProfileRepository? profiles,
  FakeAuthRepository? auth,
  bool settle = true,
}) async {
  useDeviceLocale(tester, 'en');
  // Tall enough to build the whole screen.
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 2000);
  addTearDown(tester.view.reset);
  await pumpApp(
    tester,
    auth: auth ?? FakeAuthRepository(user: testUser),
    profiles: profiles ?? _profiles(),
    friends: friends,
  );
  await tester.tap(find.text('Ranking'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await pumpFrames(tester);
  }
}

/// The names in the ranking, from the top.
List<String> _order(WidgetTester tester, List<String> names) {
  double top(String name) => tester.getTopLeft(find.text(name)).dy;
  return [...names]..sort((a, b) => top(a).compareTo(top(b)));
}

Finder _row(String uid) => find.byKey(ValueKey('ranking-$uid'));

Future<void> _send(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextField), code);
  await tapText(tester, 'Send request');
}

void main() {
  setUp(useEmptyPreferences);

  group('ranking', () {
    testWidgets('without friends shows only you and an empty state', (
      tester,
    ) async {
      await _open(tester, friends: FakeFriendsRepository());

      expect(find.text('Ana (you)'), findsOneWidget);
      expect(find.text('20 XP'), findsOneWidget);
      expect(find.text('No friends yet'), findsOneWidget);
      expect(find.text('ABCD2345'), findsOneWidget);
    });

    testWidgets('orders friends and counts a stale week as 0', (tester) async {
      final friends = FakeFriendsRepository()
        ..add(friendshipWith('2', 'Beto'))
        ..add(friendshipWith('3', 'Caro'));
      final profiles = _profiles()
        ..others['2'] = _public('Beto', 50)
        // Last week's 900 XP no longer counts.
        ..others['3'] = _public('Caro', 900, week: '2026-W47');
      await _open(tester, friends: friends, profiles: profiles);

      expect(_order(tester, ['Caro', 'Ana (you)', 'Beto']), [
        'Beto',
        'Ana (you)',
        'Caro',
      ]);
      expect(
        find.descendant(of: _row('3'), matching: find.text('0 XP')),
        findsOneWidget,
      );
      expect(find.text('900 XP'), findsNothing);
      expect(find.text('No friends yet'), findsNothing);
    });

    testWidgets('your own stale week also counts as 0', (tester) async {
      await _open(
        tester,
        friends: FakeFriendsRepository(),
        profiles: _profiles(xp: 70, week: '2026-W47'),
      );

      expect(find.text('0 XP'), findsOneWidget);
      expect(find.text('70 XP'), findsNothing);
    });

    testWidgets("a friend's new XP reorders it without refreshing", (
      tester,
    ) async {
      final friends = FakeFriendsRepository()..add(friendshipWith('2', 'Beto'));
      final profiles = _profiles()..others['2'] = _public('Beto', 4);
      await _open(tester, friends: friends, profiles: profiles);
      expect(_order(tester, ['Ana (you)', 'Beto']), ['Ana (you)', 'Beto']);

      profiles.emitOther('2', _public('Beto', 64));
      await tester.pumpAndSettle();

      expect(find.text('64 XP'), findsOneWidget);
      expect(_order(tester, ['Ana (you)', 'Beto']), ['Beto', 'Ana (you)']);
    });

    testWidgets('an unreadable friend does not hide the others', (
      tester,
    ) async {
      final friends = FakeFriendsRepository()
        ..add(friendshipWith('2', 'Beto'))
        ..add(friendshipWith('3', 'Caro'));
      final profiles = _profiles()
        ..others['3'] = _public('Caro', 8)
        ..denied.add('2');
      await _open(tester, friends: friends, profiles: profiles);

      expect(find.text("Couldn't load XP"), findsOneWidget);
      expect(find.text('8 XP'), findsOneWidget);

      profiles
        ..denied.clear()
        ..others['2'] = _public('Beto', 12);
      await tester.tap(find.byTooltip('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('12 XP'), findsOneWidget);
    });

    testWidgets('pending requests are not ranked or read', (tester) async {
      final friends = FakeFriendsRepository()
        ..add(_requestFrom('2', 'Beto'))
        ..add(friendshipWith('3', 'Caro', status: FriendshipStatus.pending));
      final profiles = _profiles();
      await _open(tester, friends: friends, profiles: profiles);

      expect(_row('2'), findsNothing);
      expect(_row('3'), findsNothing);
      expect(profiles.watched, isNot(contains('2')));
      expect(profiles.watched, isNot(contains('3')));
    });

    testWidgets('a failed list offers to try again', (tester) async {
      final friends = FakeFriendsRepository()..watchFails = true;
      await _open(tester, friends: friends);
      expect(find.text("Couldn't load your friends"), findsOneWidget);

      friends.watchFails = false;
      await tapText(tester, 'Try again');
      expect(find.text('Ana (you)'), findsOneWidget);
    });

    testWidgets('offline without a saved list does not claim no friends', (
      tester,
    ) async {
      final friends = FakeFriendsRepository()..isFromCache = true;
      await _open(tester, friends: friends, settle: false);

      expect(
        find.text('Waiting for a connection to check your friends…'),
        findsOneWidget,
      );
      expect(find.text('No friends yet'), findsNothing);
    });

    testWidgets('without a profile there is a way to retry', (tester) async {
      await _open(
        tester,
        friends: FakeFriendsRepository(),
        profiles: FakeProfileRepository(),
      );

      expect(find.text('No progress yet'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('requests', () {
    testWidgets('a new request appears live and can be accepted', (
      tester,
    ) async {
      final friends = FakeFriendsRepository();
      final profiles = _profiles()..others['2'] = _public('Beto', 33);
      await _open(tester, friends: friends, profiles: profiles);
      expect(find.text('Friend requests'), findsNothing);

      friends.add(_requestFrom('2', 'Beto'));
      await tester.pumpAndSettle();
      expect(find.text('Friend requests'), findsOneWidget);

      await tapText(tester, 'Accept');

      expect(friends.calls, ['accept 1_2']);
      expect(find.text('Friend requests'), findsNothing);
      expect(find.text('33 XP'), findsOneWidget);
    });

    testWidgets('the recipient can decline', (tester) async {
      final friends = FakeFriendsRepository()..add(_requestFrom('2', 'Beto'));
      await _open(tester, friends: friends);

      await tapText(tester, 'Decline');

      expect(friends.calls, ['delete 1_2']);
      expect(find.text('Beto'), findsNothing);
    });

    testWidgets('the sender can only cancel', (tester) async {
      final friends = FakeFriendsRepository()
        ..add(friendshipWith('2', 'Beto', status: FriendshipStatus.pending));
      await _open(tester, friends: friends);

      expect(find.text('Sent requests'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);
      await tapText(tester, 'Cancel request');

      expect(friends.calls, ['delete 1_2']);
      expect(find.text('Sent requests'), findsNothing);
    });

    testWidgets('a refused answer is explained', (tester) async {
      final friends = FakeFriendsRepository()
        ..add(_requestFrom('2', 'Beto'))
        ..failure = DataFailure.permissionDenied;
      await _open(tester, friends: friends);

      await tapText(tester, 'Accept');

      expect(find.textContaining('may have just changed'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
    });

    testWidgets('accept is off at the limit, decline still works', (
      tester,
    ) async {
      final friends = FakeFriendsRepository()
        ..add(_requestFrom('new', 'Extra'));
      for (var i = 0; i < maxFriendships; i++) {
        friends.add(friendshipWith('f$i', 'Friend $i'));
      }
      await _open(tester, friends: friends);

      final accept = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Accept'),
      );
      expect(accept.onPressed, isNull);
      expect(find.textContaining('the most allowed'), findsOneWidget);

      await tapText(tester, 'Decline');
      expect(friends.calls, ['delete 1_new']);
    });

    testWidgets('removing a friend asks first', (tester) async {
      final friends = FakeFriendsRepository()..add(friendshipWith('2', 'Beto'));
      await _open(tester, friends: friends);

      await tester.tap(find.byTooltip('Remove Beto'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Cancel');
      expect(friends.calls, isEmpty);

      await tester.tap(find.byTooltip('Remove Beto'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Remove');

      expect(friends.calls, ['delete 1_2']);
      expect(_row('2'), findsNothing);
      expect(find.text('No friends yet'), findsOneWidget);
    });
  });

  group('adding a friend', () {
    FakeFriendsRepository withBeto() =>
        FakeFriendsRepository()..addCode('WXYZ6789', '2', 'Beto');

    testWidgets('sends a request with both profile names', (tester) async {
      final friends = withBeto();
      await _open(tester, friends: friends);

      await _send(tester, ' wxyz-6789 ');

      expect(friends.calls, ['find WXYZ6789', 'send 1_2']);
      expect(friends.friendships['1_2']!.names, {'1': 'Ana', '2': 'Beto'});
      expect(friends.friendships['1_2']!.status, FriendshipStatus.pending);
      expect(find.text('Request sent to Beto.'), findsOneWidget);
      expect(find.text('Sent requests'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    final local = {
      'ABC': 'A friend code has 8 letters and numbers',
      'abcd2345': "That's your own code.",
    };
    for (final MapEntry(key: input, value: message) in local.entries) {
      testWidgets('rejects "$input" without asking the server', (tester) async {
        final friends = withBeto();
        await _open(tester, friends: friends);

        await _send(tester, input);

        expect(find.textContaining(message), findsOneWidget);
        expect(friends.calls, isEmpty);
      });
    }

    testWidgets('says when no one has the code', (tester) async {
      final friends = withBeto();
      await _open(tester, friends: friends);

      await _send(tester, 'QRST4567');

      expect(find.textContaining('No one has that code'), findsOneWidget);
      expect(friends.calls, ['find QRST4567']);
    });

    testWidgets('does not send a second request', (tester) async {
      final friends = withBeto()..add(friendshipWith('2', 'Beto'));
      await _open(tester, friends: friends);

      await _send(tester, 'WXYZ6789');

      expect(find.text("You're already friends."), findsOneWidget);
      expect(friends.calls, ['find WXYZ6789']);
    });

    testWidgets('offline is explained and the code is kept', (tester) async {
      final friends = withBeto()..failure = DataFailure.network;
      await _open(tester, friends: friends);

      await _send(tester, 'WXYZ6789');

      expect(find.textContaining('No connection'), findsOneWidget);
      expect(find.text('WXYZ6789'), findsOneWidget);
    });

    testWidgets('shows progress and ignores a second tap', (tester) async {
      final friends = withBeto()..gate = Completer<void>();
      await _open(tester, friends: friends);

      await tester.enterText(find.byType(TextField), 'WXYZ6789');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      friends.gate!.complete();
      await tester.pumpAndSettle();
      expect(friends.calls, ['find WXYZ6789', 'send 1_2']);
    });

    testWidgets('your code can be copied', (tester) async {
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await _open(tester, friends: FakeFriendsRepository());

      await tapText(tester, 'Copy code');

      expect(copied, 'ABCD2345');
      expect(find.text('Code copied'), findsOneWidget);
    });
  });
}
