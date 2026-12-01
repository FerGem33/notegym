import 'package:final_proyect/features/auth/domain/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('email', () {
    expect(AuthValidators.email(''), FieldError.required);
    expect(AuthValidators.email('   '), FieldError.required);
    for (final bad in ['ana', 'ana@', '@x.com', 'ana@x', 'a na@x.com']) {
      expect(AuthValidators.email(bad), FieldError.invalidEmail, reason: bad);
    }
    expect(AuthValidators.email('${'a' * 250}@x.com'), FieldError.invalidEmail);
    expect(AuthValidators.email(' ana+music@mail.example.com '), isNull);
  });

  test('display name uses the trimmed length', () {
    expect(AuthValidators.displayName('  '), FieldError.required);
    expect(AuthValidators.displayName(' A '), FieldError.nameLength);
    expect(AuthValidators.displayName('Al'), isNull);
    expect(AuthValidators.displayName('a' * 24), isNull);
    expect(AuthValidators.displayName('a' * 25), FieldError.nameLength);
    // Same count as firestore.rules, where an emoji is two.
    expect(AuthValidators.displayName('🎵' * 12), isNull);
    expect(AuthValidators.displayName('🎵' * 13), FieldError.nameLength);
    expect(AuthValidators.displayName('ñ' * 24), isNull);
    expect(AuthValidators.displayName('An\na'), FieldError.nameCharacters);
    expect(AuthValidators.displayName('José Ñandú'), isNull);
  });

  // The same lists as firebase-tests/users.test.js.
  test('display name rejects invisible and text-direction characters', () {
    const forbidden = [
      0x061C, 0x180E, 0x200B, 0x200E, 0x200F, 0x2028, 0x2029, 0x202A, 0x202E, //
      0x2060, 0x2064, 0x2066, 0x2069, 0xFEFF,
    ];
    for (final code in forbidden) {
      expect(
        AuthValidators.displayName('An${String.fromCharCode(code)}a'),
        FieldError.nameCharacters,
        reason: code.toRadixString(16),
      );
    }
    // Joiners are needed by some emoji and scripts.
    expect(AuthValidators.displayName('👩\u200D🎤 Ana'), isNull);
    expect(AuthValidators.displayName('می\u200Cخواهم'), isNull);
    expect(AuthValidators.displayName("Zoë O'Hara-山田"), isNull);
  });

  test('new password follows the Firebase policy', () {
    expect(AuthValidators.newPassword(''), FieldError.required);
    expect(AuthValidators.newPassword('abc1234'), FieldError.passwordTooShort);
    expect(
      AuthValidators.newPassword('a1${'x' * 4095}'),
      FieldError.passwordTooLong,
    );
    expect(
      AuthValidators.newPassword('ABCDEFG1'),
      FieldError.passwordNeedsLowercase,
    );
    expect(
      AuthValidators.newPassword('abcdefgh'),
      FieldError.passwordNeedsNumber,
    );
    expect(AuthValidators.newPassword('abcdefg1'), isNull);
  });

  test('signing in only requires a password', () {
    expect(AuthValidators.currentPassword(''), FieldError.required);
    expect(AuthValidators.currentPassword('x'), isNull);
  });

  test('confirmation must match exactly', () {
    expect(AuthValidators.confirmation('', 'abc'), FieldError.required);
    expect(
      AuthValidators.confirmation('abc ', 'abc'),
      FieldError.passwordMismatch,
    );
    expect(AuthValidators.confirmation('abc', 'abc'), isNull);
  });
}
