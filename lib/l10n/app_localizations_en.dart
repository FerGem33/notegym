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
  String get previewNote =>
      'Temporary button to preview the app. Accounts are not available yet.';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginPlaceholder =>
      'Signing in with email and password will be here.';

  @override
  String get loginPreview => 'Preview the app';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerPlaceholder => 'You will create your account here.';

  @override
  String get registerBackToLogin => 'Back to log in';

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
  String get profileOpenLogin => 'Open log in screen';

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
}
