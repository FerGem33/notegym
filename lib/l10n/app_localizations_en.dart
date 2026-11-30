// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Music Practice';

  @override
  String get navLearn => 'Learn';

  @override
  String get navRanking => 'Ranking';

  @override
  String get navProfile => 'Profile';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Try again';

  @override
  String get placeholderBadge => 'In development';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get registerTitle => 'Create account';

  @override
  String get learnSubtitle => 'Choose a practice mode';

  @override
  String get noteReadingTitle => 'Note reading';

  @override
  String get noteReadingSummary => 'Read notes on the staff';

  @override
  String get noteReadingPlaceholder =>
      'You will see a note on the staff and answer on a piano.';

  @override
  String get intervalsTitle => 'Intervals';

  @override
  String get intervalsSummary => 'Recognize intervals by ear';

  @override
  String get intervalsPlaceholder =>
      'You will hear two notes and name the interval.';

  @override
  String get chordsTitle => 'Chords';

  @override
  String get chordsSummary => 'Recognize chord quality by ear';

  @override
  String get chordsPlaceholder => 'You will hear a chord and name its quality.';

  @override
  String get previewResults => 'Preview results screen';

  @override
  String get resultsTitle => 'Round results';

  @override
  String get resultsPlaceholder =>
      'Your score, accuracy and XP will appear after each round.';

  @override
  String get backToLearn => 'Back to Learn';

  @override
  String get rankingTitle => 'Friends and ranking';

  @override
  String get rankingPlaceholder =>
      'Your friends and the weekly ranking will appear here.';

  @override
  String get profileTitle => 'Profile and stats';

  @override
  String get profilePlaceholder =>
      'Your progress and statistics will appear here.';

  @override
  String get notFoundTitle => 'Screen not found';

  @override
  String get notFoundMessage => 'This screen doesn\'t exist.';

  @override
  String get galleryTitle => 'UI components';

  @override
  String get galleryButtons => 'Buttons';

  @override
  String get galleryButtonDefault => 'Primary button';

  @override
  String get galleryButtonLoading => 'Loading button';

  @override
  String get galleryButtonDisabled => 'Disabled button';

  @override
  String get galleryFields => 'Text fields';

  @override
  String get galleryFieldLabel => 'Sample field';

  @override
  String get galleryFieldHint => 'Type something';

  @override
  String get galleryFieldError => 'Sample error message';

  @override
  String get galleryStates => 'State views';

  @override
  String get galleryEmptyTitle => 'Nothing here yet';

  @override
  String get galleryEmptyMessage => 'Sample empty state.';

  @override
  String get galleryErrorTitle => 'Something went wrong';

  @override
  String get galleryErrorMessage => 'Sample error state.';

  @override
  String get loginSubtitle => 'Practice reading and recognizing music';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get nameLabel => 'Display name';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get backToLogin => 'Back to log in';

  @override
  String get registerSubmit => 'Create account';

  @override
  String nameHelper(int min, int max) {
    return '$min to $max characters';
  }

  @override
  String passwordHelper(int min) {
    return 'At least $min characters, with a lowercase letter and a number';
  }

  @override
  String get registerNameNotSaved =>
      'Your account was created, but your name couldn\'t be saved.';

  @override
  String get resetTitle => 'Reset password';

  @override
  String get resetInstructions =>
      'Enter your email and we\'ll send you a link to choose a new password.';

  @override
  String get resetSubmit => 'Send link';

  @override
  String get resetSent =>
      'If an account exists for that email, you\'ll receive a link shortly. Check your spam folder too.';

  @override
  String get logOut => 'Log out';

  @override
  String get accountNoName => 'No display name';

  @override
  String get sessionErrorTitle => 'Couldn\'t load your session';

  @override
  String get sessionErrorMessage =>
      'Try again. If it keeps failing, close the app and open it again.';

  @override
  String get errorRequired => 'This field is required.';

  @override
  String get errorInvalidEmail => 'Enter a valid email address.';

  @override
  String errorNameLength(int min, int max) {
    return 'Use $min to $max characters.';
  }

  @override
  String get errorNameCharacters =>
      'The name has characters that aren\'t allowed.';

  @override
  String errorPasswordTooShort(int min) {
    return 'Use at least $min characters.';
  }

  @override
  String get errorPasswordTooLong => 'The password is too long.';

  @override
  String get errorPasswordLowercase => 'Add a lowercase letter.';

  @override
  String get errorPasswordNumber => 'Add a number.';

  @override
  String get errorPasswordMismatch => 'The passwords don\'t match.';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorEmailInUse =>
      'An account with this email already exists. Log in or reset your password.';

  @override
  String get errorWeakPassword =>
      'That password doesn\'t meet the requirements. Choose another one.';

  @override
  String get errorUserDisabled => 'This account has been disabled.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get errorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get errorNotAllowed =>
      'Signing in with email isn\'t available right now.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String get noteC => 'C';

  @override
  String get noteD => 'D';

  @override
  String get noteE => 'E';

  @override
  String get noteF => 'F';

  @override
  String get noteG => 'G';

  @override
  String get noteA => 'A';

  @override
  String get noteB => 'B';

  @override
  String noteSharp(String note) {
    return '$note sharp';
  }

  @override
  String noteFlat(String note) {
    return '$note flat';
  }

  @override
  String noteWithOctave(String note, int octave) {
    return '$note $octave';
  }

  @override
  String noteEitherName(String first, String second) {
    return '$first or $second';
  }

  @override
  String get staffTrebleNote => 'Treble clef staff with one note';

  @override
  String get staffTrebleEmpty => 'Empty treble clef staff';

  @override
  String get staffBassNote => 'Bass clef staff with one note';

  @override
  String get staffBassEmpty => 'Empty bass clef staff';

  @override
  String get clefTreble => 'Treble';

  @override
  String get clefBass => 'Bass';

  @override
  String get musicDemoTitle => 'Staff and piano demo';

  @override
  String get demoPreviousNote => 'Previous note';

  @override
  String get demoNextNote => 'Next note';

  @override
  String get demoOutsideStaff => 'This note doesn\'t fit on this staff.';

  @override
  String get demoUseFlats => 'Write black keys as flats';

  @override
  String get demoNoKeysHeld => 'No keys held';

  @override
  String demoKeysHeld(int count, String names) {
    return 'Keys held ($count): $names';
  }

  @override
  String get demoOctave => 'Piano octave';

  @override
  String get creditsButton => 'Credits and licenses';

  @override
  String get creditsPiano =>
      'Piano sounds: Salamander Grand Piano V3 by Alexander Holm, CC BY 3.0 (creativecommons.org/licenses/by/3.0), modified.';

  @override
  String get audioErrorTitle => 'Couldn\'t load the piano sounds';

  @override
  String get audioErrorMessage =>
      'Try again. If it keeps failing, close the app and open it again.';

  @override
  String get demoPlayNote => 'Play note';

  @override
  String get demoPlayInterval => 'Play interval';

  @override
  String get demoPlayChord => 'Play chord';

  @override
  String get demoStop => 'Stop';

  @override
  String get demoNoSound => 'There\'s no sound for this note.';
}
