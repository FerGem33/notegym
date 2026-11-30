import 'dart:convert';
import 'dart:io';

import 'package:final_proyect/features/friends/data/friendship_mapper.dart';
import 'package:final_proyect/features/friends/domain/friendship.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_friends_repository.dart';

const _profile = PublicProfile(
  displayName: 'Ana',
  friendCode: 'ABCD2345',
  weekId: '2026-W48',
);

List<Friendship> _many(
  int count, {
  FriendshipStatus status = FriendshipStatus.accepted,
  bool incoming = false,
}) => [
  for (var i = 0; i < count; i++)
    friendshipWith(
      '${status.name}$incoming$i',
      'F$i',
      status: status,
      incoming: incoming,
    ),
];

void main() {
  test('the pair ID sorts both IDs, whoever asks', () {
    expect(friendshipId('bob', 'alice'), 'alice_bob');
    expect(friendshipId('alice', 'bob'), 'alice_bob');
    // As the rules compare text: capitals first.
    expect(friendshipId('abc', 'Zed'), 'Zed_abc');
  });

  group('stored documents', () {
    // The emulator tests send this same request through the rules.
    final fixture = jsonDecode(
      File('firebase-tests/fixtures/friend_request.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    Map<String, dynamic> stored() =>
        Map<String, dynamic>.from(fixture['request'] as Map);

    test('a request is written as the rules tests expect', () {
      final request = Friendship.request(
        fromUid: 'alice',
        fromName: 'Ana',
        toUid: 'bob',
        toName: 'Beto',
      );
      expect(request.id, fixture['pairId']);
      expect(
        friendRequestData(request, now: '<serverTimestamp>'),
        fixture['request'],
      );
    });

    test('accepting changes only the status and time', () {
      expect(acceptData(now: 1), {'status': 'accepted', 'updatedAt': 1});
    });

    test('a stored friendship is read back', () {
      final read = friendshipFromMap('alice_bob', stored());
      expect(read.requestedBy, 'alice');
      expect(read.status, FriendshipStatus.pending);
      expect(read.otherName('alice'), 'Beto');
    });

    final invalid = <String, Map<String, dynamic>>{
      'one member': {
        'members': ['alice'],
      },
      'a repeated member': {
        'members': ['alice', 'alice'],
      },
      'an unknown status': {'status': 'blocked'},
      'a requester outside': {'requestedBy': 'carol'},
      'a missing name': {
        'names': {'alice': 'Ana'},
      },
    };
    for (final MapEntry(key: name, value: change) in invalid.entries) {
      test('rejects $name', () {
        expect(
          () => friendshipFromMap('alice_bob', {...stored(), ...change}),
          throwsFormatException,
        );
      });
    }

    test('rejects an ID that does not match', () {
      expect(
        () => friendshipFromMap('alice_carol', stored()),
        throwsFormatException,
      );
    });
  });

  group('the list', () {
    final list = FriendList(
      uid: '1',
      all: [
        friendshipWith('2', 'zoe'),
        friendshipWith('3', 'Beto'),
        friendshipWith(
          '4',
          'In',
          status: FriendshipStatus.pending,
          incoming: true,
        ),
        friendshipWith('5', 'Out', status: FriendshipStatus.pending),
      ],
    );

    test('groups friends and requests, sorted by name', () {
      expect(list.friends.map((f) => f.otherName('1')), ['Beto', 'zoe']);
      expect(list.incoming.map((f) => f.otherName('1')), ['In']);
      expect(list.outgoing.map((f) => f.otherName('1')), ['Out']);
    });

    test('only an empty copy from the phone is unconfirmed', () {
      expect(const FriendList(uid: '1').isUnconfirmed, isFalse);
      expect(
        const FriendList(uid: '1', isFromCache: true).isUnconfirmed,
        isTrue,
      );
      expect(
        FriendList(uid: '1', all: list.all, isFromCache: true).isUnconfirmed,
        isFalse,
      );
    });

    test('friends and sent requests share the limit of 30', () {
      final full = FriendList(
        uid: '1',
        all: [
          ..._many(20),
          ..._many(maxFriendships - 20, status: FriendshipStatus.pending),
        ],
      );
      expect(full.canRequest, isFalse);
      expect(full.canAccept, isTrue);
      expect(FriendList(uid: '1', all: full.all.sublist(1)).canRequest, isTrue);
    });

    test('incoming requests cannot fill the limit', () {
      final many = FriendList(
        uid: '1',
        all: _many(40, status: FriendshipStatus.pending, incoming: true),
      );
      expect(many.canRequest, isTrue);
      expect(many.canAccept, isTrue);
    });

    test('no more can be accepted with 30 friends', () {
      expect(
        FriendList(uid: '1', all: _many(maxFriendships)).canAccept,
        isFalse,
      );
    });

    test('a code is checked before asking the server', () {
      FriendError? check(String code, [FriendList? against]) =>
          checkCode(code, ownProfile: _profile, list: against ?? list);
      expect(check('ABC'), FriendError.invalidCode);
      expect(check('ABCD2345'), FriendError.ownCode);
      expect(check('WXYZ6789'), isNull);
      expect(
        check('WXYZ6789', FriendList(uid: '1', all: _many(maxFriendships))),
        FriendError.limitReached,
      );
    });

    test('its owner is checked against the list', () {
      expect(checkRecipient('1', list: list), FriendError.ownCode);
      expect(checkRecipient('2', list: list), FriendError.alreadyFriends);
      expect(checkRecipient('4', list: list), FriendError.alreadyReceived);
      expect(checkRecipient('5', list: list), FriendError.alreadySent);
      expect(checkRecipient('9', list: list), isNull);
    });
  });

  group('friend codes typed by hand', () {
    test('ignore spaces, hyphens and lower case', () {
      expect(FriendCodes.normalize(' abcd-23 45\n'), 'ABCD2345');
    });

    test('need 8 characters from the alphabet', () {
      expect(FriendCodes.isValid('ABCD2345'), isTrue);
      for (final bad in [
        '', 'ABCD234', 'ABCD23456', 'ABCD2340', 'ABCD234O', //
        'ABCD234I', 'ABCD234L', 'ABCD234!', 'abcd2345',
      ]) {
        expect(FriendCodes.isValid(bad), isFalse, reason: bad);
      }
    });
  });
}
