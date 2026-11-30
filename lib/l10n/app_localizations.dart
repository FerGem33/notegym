// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Music Practice'**
  String get appName;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navRanking.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get navRanking;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @placeholderBadge.
  ///
  /// In en, this message translates to:
  /// **'In development'**
  String get placeholderBadge;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get loginCreateAccount;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// No description provided for @learnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a practice mode'**
  String get learnSubtitle;

  /// No description provided for @noteReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Note reading'**
  String get noteReadingTitle;

  /// No description provided for @noteReadingSummary.
  ///
  /// In en, this message translates to:
  /// **'Read notes on the staff'**
  String get noteReadingSummary;

  /// No description provided for @noteReadingPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'You will see a note on the staff and answer on a piano.'**
  String get noteReadingPlaceholder;

  /// No description provided for @intervalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get intervalsTitle;

  /// No description provided for @intervalsSummary.
  ///
  /// In en, this message translates to:
  /// **'Recognize intervals by ear'**
  String get intervalsSummary;

  /// No description provided for @intervalsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'You will hear two notes and name the interval.'**
  String get intervalsPlaceholder;

  /// No description provided for @chordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chords'**
  String get chordsTitle;

  /// No description provided for @chordsSummary.
  ///
  /// In en, this message translates to:
  /// **'Recognize chord quality by ear'**
  String get chordsSummary;

  /// No description provided for @chordsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'You will hear a chord and name its quality.'**
  String get chordsPlaceholder;

  /// No description provided for @previewResults.
  ///
  /// In en, this message translates to:
  /// **'Preview results screen'**
  String get previewResults;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Round results'**
  String get resultsTitle;

  /// No description provided for @resultsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your score, accuracy and XP will appear after each round.'**
  String get resultsPlaceholder;

  /// No description provided for @backToLearn.
  ///
  /// In en, this message translates to:
  /// **'Back to Learn'**
  String get backToLearn;

  /// No description provided for @rankingTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends and ranking'**
  String get rankingTitle;

  /// No description provided for @rankingPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your friends and the weekly ranking will appear here.'**
  String get rankingPlaceholder;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile and stats'**
  String get profileTitle;

  /// No description provided for @profilePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your progress and statistics will appear here.'**
  String get profilePlaceholder;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This screen doesn\'t exist.'**
  String get notFoundMessage;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'UI components'**
  String get galleryTitle;

  /// No description provided for @galleryButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get galleryButtons;

  /// No description provided for @galleryButtonDefault.
  ///
  /// In en, this message translates to:
  /// **'Primary button'**
  String get galleryButtonDefault;

  /// No description provided for @galleryButtonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading button'**
  String get galleryButtonLoading;

  /// No description provided for @galleryButtonDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled button'**
  String get galleryButtonDisabled;

  /// No description provided for @galleryFields.
  ///
  /// In en, this message translates to:
  /// **'Text fields'**
  String get galleryFields;

  /// No description provided for @galleryFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample field'**
  String get galleryFieldLabel;

  /// No description provided for @galleryFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Type something'**
  String get galleryFieldHint;

  /// No description provided for @galleryFieldError.
  ///
  /// In en, this message translates to:
  /// **'Sample error message'**
  String get galleryFieldError;

  /// No description provided for @galleryStates.
  ///
  /// In en, this message translates to:
  /// **'State views'**
  String get galleryStates;

  /// No description provided for @galleryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get galleryEmptyTitle;

  /// No description provided for @galleryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Sample empty state.'**
  String get galleryEmptyMessage;

  /// No description provided for @galleryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get galleryErrorTitle;

  /// No description provided for @galleryErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Sample error state.'**
  String get galleryErrorMessage;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Practice reading and recognizing music'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get nameLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogin;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerSubmit;

  /// No description provided for @nameHelper.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} characters'**
  String nameHelper(int min, int max);

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least {min} characters, with a lowercase letter and a number'**
  String passwordHelper(int min);

  /// No description provided for @registerNameNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your account was created, but your name couldn\'t be saved.'**
  String get registerNameNotSaved;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetTitle;

  /// No description provided for @resetInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to choose a new password.'**
  String get resetInstructions;

  /// No description provided for @resetSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get resetSubmit;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, you\'ll receive a link shortly. Check your spam folder too.'**
  String get resetSent;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @accountNoName.
  ///
  /// In en, this message translates to:
  /// **'No display name'**
  String get accountNoName;

  /// No description provided for @sessionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your session'**
  String get sessionErrorTitle;

  /// No description provided for @sessionErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it keeps failing, close the app and open it again.'**
  String get sessionErrorMessage;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get errorRequired;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorInvalidEmail;

  /// No description provided for @errorNameLength.
  ///
  /// In en, this message translates to:
  /// **'Use {min} to {max} characters.'**
  String errorNameLength(int min, int max);

  /// No description provided for @errorNameCharacters.
  ///
  /// In en, this message translates to:
  /// **'The name has characters that aren\'t allowed.'**
  String get errorNameCharacters;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters.'**
  String errorPasswordTooShort(int min);

  /// No description provided for @errorPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'The password is too long.'**
  String get errorPasswordTooLong;

  /// No description provided for @errorPasswordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Add a lowercase letter.'**
  String get errorPasswordLowercase;

  /// No description provided for @errorPasswordNumber.
  ///
  /// In en, this message translates to:
  /// **'Add a number.'**
  String get errorPasswordNumber;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get errorPasswordMismatch;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Log in or reset your password.'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password doesn\'t meet the requirements. Choose another one.'**
  String get errorWeakPassword;

  /// No description provided for @errorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get errorUserDisabled;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get errorNetwork;

  /// No description provided for @errorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Signing in with email isn\'t available right now.'**
  String get errorNotAllowed;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// No description provided for @noteC.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get noteC;

  /// No description provided for @noteD.
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get noteD;

  /// No description provided for @noteE.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get noteE;

  /// No description provided for @noteF.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get noteF;

  /// No description provided for @noteG.
  ///
  /// In en, this message translates to:
  /// **'G'**
  String get noteG;

  /// No description provided for @noteA.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get noteA;

  /// No description provided for @noteB.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get noteB;

  /// No description provided for @noteSharp.
  ///
  /// In en, this message translates to:
  /// **'{note} sharp'**
  String noteSharp(String note);

  /// No description provided for @noteFlat.
  ///
  /// In en, this message translates to:
  /// **'{note} flat'**
  String noteFlat(String note);

  /// No description provided for @noteWithOctave.
  ///
  /// In en, this message translates to:
  /// **'{note} {octave}'**
  String noteWithOctave(String note, int octave);

  /// No description provided for @noteEitherName.
  ///
  /// In en, this message translates to:
  /// **'{first} or {second}'**
  String noteEitherName(String first, String second);

  /// No description provided for @staffTrebleNote.
  ///
  /// In en, this message translates to:
  /// **'Treble clef staff with one note'**
  String get staffTrebleNote;

  /// No description provided for @staffTrebleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty treble clef staff'**
  String get staffTrebleEmpty;

  /// No description provided for @staffBassNote.
  ///
  /// In en, this message translates to:
  /// **'Bass clef staff with one note'**
  String get staffBassNote;

  /// No description provided for @staffBassEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty bass clef staff'**
  String get staffBassEmpty;

  /// No description provided for @clefTreble.
  ///
  /// In en, this message translates to:
  /// **'Treble'**
  String get clefTreble;

  /// No description provided for @clefBass.
  ///
  /// In en, this message translates to:
  /// **'Bass'**
  String get clefBass;

  /// No description provided for @musicDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff and piano demo'**
  String get musicDemoTitle;

  /// No description provided for @demoPreviousNote.
  ///
  /// In en, this message translates to:
  /// **'Previous note'**
  String get demoPreviousNote;

  /// No description provided for @demoNextNote.
  ///
  /// In en, this message translates to:
  /// **'Next note'**
  String get demoNextNote;

  /// No description provided for @demoOutsideStaff.
  ///
  /// In en, this message translates to:
  /// **'This note doesn\'t fit on this staff.'**
  String get demoOutsideStaff;

  /// No description provided for @demoUseFlats.
  ///
  /// In en, this message translates to:
  /// **'Write black keys as flats'**
  String get demoUseFlats;

  /// No description provided for @demoNoKeysHeld.
  ///
  /// In en, this message translates to:
  /// **'No keys held'**
  String get demoNoKeysHeld;

  /// No description provided for @demoKeysHeld.
  ///
  /// In en, this message translates to:
  /// **'Keys held ({count}): {names}'**
  String demoKeysHeld(int count, String names);

  /// No description provided for @demoOctave.
  ///
  /// In en, this message translates to:
  /// **'Piano octave'**
  String get demoOctave;

  /// No description provided for @creditsButton.
  ///
  /// In en, this message translates to:
  /// **'Credits and licenses'**
  String get creditsButton;

  /// No description provided for @creditsPiano.
  ///
  /// In en, this message translates to:
  /// **'Piano sounds: Salamander Grand Piano V3 by Alexander Holm, CC BY 3.0 (creativecommons.org/licenses/by/3.0), modified.'**
  String get creditsPiano;

  /// No description provided for @audioErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the piano sounds'**
  String get audioErrorTitle;

  /// No description provided for @audioErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it keeps failing, close the app and open it again.'**
  String get audioErrorMessage;

  /// No description provided for @demoPlayNote.
  ///
  /// In en, this message translates to:
  /// **'Play note'**
  String get demoPlayNote;

  /// No description provided for @demoPlayInterval.
  ///
  /// In en, this message translates to:
  /// **'Play interval'**
  String get demoPlayInterval;

  /// No description provided for @demoPlayChord.
  ///
  /// In en, this message translates to:
  /// **'Play chord'**
  String get demoPlayChord;

  /// No description provided for @demoStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get demoStop;

  /// No description provided for @demoNoSound.
  ///
  /// In en, this message translates to:
  /// **'There\'s no sound for this note.'**
  String get demoNoSound;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
