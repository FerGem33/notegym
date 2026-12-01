/// Why a form value was rejected.
enum FieldError {
  required,
  invalidEmail,
  nameLength,
  nameCharacters,
  passwordTooShort,
  passwordTooLong,
  passwordNeedsLowercase,
  passwordNeedsNumber,
  passwordMismatch,
}

/// Form rules. The password rules mirror the policy enforced by Firebase
/// (console: Authentication > Settings > Password policy); change both together.
abstract final class AuthValidators {
  static const emailMaxLength = 254;
  static const nameMinLength = 2;
  static const nameMaxLength = 24;
  static const passwordMinLength = 8;
  static const passwordMaxLength = 4096;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _lowercase = RegExp('[a-z]');
  static final _number = RegExp('[0-9]');
  // Control characters, plus invisible and text-direction ones that could
  // make one name look like another in a friend list. Zero-width joiners stay:
  // emoji and some scripts need them. firestore.rules has the same list.
  static final _forbidden = RegExp(
    r'[\x00-\x1F\x7F-\x9F\u061C\u180E\u200B\u200E\u200F\u2028-\u202E'
    r'\u2060-\u2064\u2066-\u2069\uFEFF]',
  );

  /// Surrounding spaces are ignored; send the trimmed value.
  static FieldError? email(String value) {
    final email = value.trim();
    if (email.isEmpty) return FieldError.required;
    if (email.length > emailMaxLength || !_email.hasMatch(email)) {
      return FieldError.invalidEmail;
    }
    return null;
  }

  /// Surrounding spaces are ignored; save the trimmed value.
  static FieldError? displayName(String value) {
    final name = value.trim();
    if (name.isEmpty) return FieldError.required;
    if (_forbidden.hasMatch(name)) return FieldError.nameCharacters;
    // UTF-16 units, as firestore.rules counts them: an emoji counts as two.
    if (name.length < nameMinLength || name.length > nameMaxLength) {
      return FieldError.nameLength;
    }
    return null;
  }

  /// For choosing a password. Passwords are never trimmed.
  static FieldError? newPassword(String value) {
    if (value.isEmpty) return FieldError.required;
    if (value.length < passwordMinLength) return FieldError.passwordTooShort;
    if (value.length > passwordMaxLength) return FieldError.passwordTooLong;
    if (!_lowercase.hasMatch(value)) return FieldError.passwordNeedsLowercase;
    if (!_number.hasMatch(value)) return FieldError.passwordNeedsNumber;
    return null;
  }

  /// For signing in. Older passwords may not follow today's rules.
  static FieldError? currentPassword(String value) =>
      value.isEmpty ? FieldError.required : null;

  static FieldError? confirmation(String value, String password) {
    if (value.isEmpty) return FieldError.required;
    return value == password ? null : FieldError.passwordMismatch;
  }
}
