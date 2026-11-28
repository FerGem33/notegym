import 'dart:math';

/// Random codes without characters that are easy to confuse (0 O, 1 I L).
class FriendCodeGenerator {
  /// Pass a seeded [random] only in tests.
  FriendCodeGenerator([Random? random]) : _random = random ?? Random.secure();

  static const alphabet = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
  static const length = 8;

  final Random _random;

  String next([int size = length]) => String.fromCharCodes([
    for (var i = 0; i < size; i++)
      alphabet.codeUnitAt(_random.nextInt(alphabet.length)),
  ]);
}
