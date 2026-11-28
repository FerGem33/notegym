import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/domain/validators.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

extension AuthMessages on AppLocalizations {
  String authFailureMessage(AuthFailure failure) => switch (failure) {
    AuthFailure.invalidCredentials => errorInvalidCredentials,
    AuthFailure.emailInUse => errorEmailInUse,
    AuthFailure.invalidEmail => errorInvalidEmail,
    AuthFailure.weakPassword => errorWeakPassword,
    AuthFailure.userDisabled => errorUserDisabled,
    AuthFailure.tooManyRequests => errorTooManyRequests,
    AuthFailure.network => errorNetwork,
    AuthFailure.notAllowed => errorNotAllowed,
    AuthFailure.unknown => errorUnknown,
  };

  /// Null when there is nothing to show.
  String? fieldErrorMessage(FieldError? error) => switch (error) {
    null => null,
    FieldError.required => errorRequired,
    FieldError.invalidEmail => errorInvalidEmail,
    FieldError.nameLength => errorNameLength(
      AuthValidators.nameMinLength,
      AuthValidators.nameMaxLength,
    ),
    FieldError.nameCharacters => errorNameCharacters,
    FieldError.passwordTooShort => errorPasswordTooShort(
      AuthValidators.passwordMinLength,
    ),
    FieldError.passwordTooLong => errorPasswordTooLong,
    FieldError.passwordNeedsLowercase => errorPasswordLowercase,
    FieldError.passwordNeedsNumber => errorPasswordNumber,
    FieldError.passwordMismatch => errorPasswordMismatch,
  };
}
