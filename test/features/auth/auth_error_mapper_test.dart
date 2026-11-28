import 'package:final_proyect/features/auth/data/auth_error_mapper.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/domain/validators.dart';
import 'package:final_proyect/features/auth/presentation/auth_messages.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('wrong email and wrong password give the same failure', () {
    for (final code in [
      'invalid-credential',
      'wrong-password',
      'user-not-found',
      'INVALID_LOGIN_CREDENTIALS',
    ]) {
      expect(authFailureFromCode(code), AuthFailure.invalidCredentials);
    }
  });

  test('maps the other Firebase codes', () {
    const expected = {
      'email-already-in-use': AuthFailure.emailInUse,
      'invalid-email': AuthFailure.invalidEmail,
      'weak-password': AuthFailure.weakPassword,
      'password-does-not-meet-requirements': AuthFailure.weakPassword,
      'user-disabled': AuthFailure.userDisabled,
      'too-many-requests': AuthFailure.tooManyRequests,
      'network-request-failed': AuthFailure.network,
      'operation-not-allowed': AuthFailure.notAllowed,
      'something-new': AuthFailure.unknown,
    };
    for (final MapEntry(key: code, value: failure) in expected.entries) {
      expect(authFailureFromCode(code), failure, reason: code);
    }
  });

  test('every error has a message in both languages', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final failure in AuthFailure.values) {
        expect(l10n.authFailureMessage(failure), isNotEmpty);
      }
      for (final error in FieldError.values) {
        expect(l10n.fieldErrorMessage(error), isNotEmpty);
      }
    }
    final spanish = lookupAppLocalizations(const Locale('es'));
    expect(
      spanish.fieldErrorMessage(FieldError.nameLength),
      'Usa de 2 a 24 caracteres.',
    );
  });
}
