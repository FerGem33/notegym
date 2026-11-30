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
  /// **'NoteGym'**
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

  /// No description provided for @noteReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Note reading'**
  String get noteReadingTitle;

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

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Round results'**
  String get resultsTitle;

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

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile and stats'**
  String get profileTitle;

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

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Train your music reading and your ear'**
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

  /// No description provided for @unitTreble.
  ///
  /// In en, this message translates to:
  /// **'Treble clef'**
  String get unitTreble;

  /// No description provided for @unitBass.
  ///
  /// In en, this message translates to:
  /// **'Bass clef'**
  String get unitBass;

  /// No description provided for @unitAccidentals.
  ///
  /// In en, this message translates to:
  /// **'Accidentals'**
  String get unitAccidentals;

  /// No description provided for @unitCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get unitCompleted;

  /// No description provided for @unitRounds.
  ///
  /// In en, this message translates to:
  /// **'Passing rounds: {done} of {total}'**
  String unitRounds(int done, int total);

  /// No description provided for @readingRules.
  ///
  /// In en, this message translates to:
  /// **'Rounds last {seconds} seconds. A round passes with {percent}% or more and at least {answers} answers.'**
  String readingRules(int seconds, int percent, int answers);

  /// No description provided for @readingTrebleSummary.
  ///
  /// In en, this message translates to:
  /// **'Notes from C4 to A5'**
  String get readingTrebleSummary;

  /// No description provided for @readingBassSummary.
  ///
  /// In en, this message translates to:
  /// **'Notes from E2 to C4'**
  String get readingBassSummary;

  /// No description provided for @readingAccidentalsSummary.
  ///
  /// In en, this message translates to:
  /// **'Sharps and flats in both clefs'**
  String get readingAccidentalsSummary;

  /// No description provided for @readingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which note is this?'**
  String get readingQuestion;

  /// No description provided for @readingScore.
  ///
  /// In en, this message translates to:
  /// **'Correct: {score} · In a row: {run}'**
  String readingScore(int score, int run);

  /// No description provided for @secondsLeft.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second left} other{{seconds} seconds left}}'**
  String secondsLeft(int seconds);

  /// No description provided for @answerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct! It\'s {note}.'**
  String answerCorrect(String note);

  /// No description provided for @answerWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. It was {note}.'**
  String answerWrong(String note);

  /// No description provided for @playWithoutSound.
  ///
  /// In en, this message translates to:
  /// **'Play without sound'**
  String get playWithoutSound;

  /// No description provided for @pausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pausedTitle;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @quitTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit this round?'**
  String get quitTitle;

  /// No description provided for @quitMessage.
  ///
  /// In en, this message translates to:
  /// **'This round won\'t be saved.'**
  String get quitMessage;

  /// No description provided for @quitCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get quitCancel;

  /// No description provided for @quitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quitConfirm;

  /// No description provided for @totalXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String totalXp(int xp);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1-day streak} other{{days}-day streak}}'**
  String streakDays(int days);

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Today: {xp} of {goal} XP'**
  String dailyGoal(int xp, int goal);

  /// No description provided for @weekXp.
  ///
  /// In en, this message translates to:
  /// **'This week: {xp} XP'**
  String weekXp(int xp);

  /// No description provided for @progressErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your progress'**
  String get progressErrorTitle;

  /// No description provided for @progressErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'You can still practice. Try again to see your progress.'**
  String get progressErrorMessage;

  /// No description provided for @progressMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'No progress yet'**
  String get progressMissingTitle;

  /// No description provided for @progressMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your profile isn\'t ready. Check your connection and try again.'**
  String get progressMissingMessage;

  /// No description provided for @resultsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No results yet'**
  String get resultsEmptyTitle;

  /// No description provided for @resultsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Finish a round to see your results.'**
  String get resultsEmptyMessage;

  /// No description provided for @resultsXp.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String resultsXp(int xp);

  /// No description provided for @resultsBonus.
  ///
  /// In en, this message translates to:
  /// **'Includes a {xp} XP accuracy bonus'**
  String resultsBonus(int xp);

  /// No description provided for @resultsXpCap.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP is the most one round can earn'**
  String resultsXpCap(int xp);

  /// No description provided for @resultsScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {answered} correct'**
  String resultsScore(int correct, int answered);

  /// No description provided for @resultsAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy: {percent}%'**
  String resultsAccuracy(int percent);

  /// No description provided for @resultsPassed.
  ///
  /// In en, this message translates to:
  /// **'This round passed.'**
  String get resultsPassed;

  /// No description provided for @resultsUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit}: {status}'**
  String resultsUnit(String unit, String status);

  /// No description provided for @resultsNotPassed.
  ///
  /// In en, this message translates to:
  /// **'To count toward the unit, get {percent}% or more with at least {answers} answers.'**
  String resultsNotPassed(int percent, int answers);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saveSynced.
  ///
  /// In en, this message translates to:
  /// **'Progress saved'**
  String get saveSynced;

  /// No description provided for @saveWaiting.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It will sync when you\'re online.'**
  String get saveWaiting;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this round.'**
  String get saveFailed;

  /// No description provided for @saveNothing.
  ///
  /// In en, this message translates to:
  /// **'No answers, so nothing was saved.'**
  String get saveNothing;

  /// No description provided for @intervalMinorSecond.
  ///
  /// In en, this message translates to:
  /// **'Minor 2nd'**
  String get intervalMinorSecond;

  /// No description provided for @intervalMajorSecond.
  ///
  /// In en, this message translates to:
  /// **'Major 2nd'**
  String get intervalMajorSecond;

  /// No description provided for @intervalMinorThird.
  ///
  /// In en, this message translates to:
  /// **'Minor 3rd'**
  String get intervalMinorThird;

  /// No description provided for @intervalMajorThird.
  ///
  /// In en, this message translates to:
  /// **'Major 3rd'**
  String get intervalMajorThird;

  /// No description provided for @intervalPerfectFourth.
  ///
  /// In en, this message translates to:
  /// **'Perfect 4th'**
  String get intervalPerfectFourth;

  /// No description provided for @intervalTritone.
  ///
  /// In en, this message translates to:
  /// **'Tritone'**
  String get intervalTritone;

  /// No description provided for @intervalPerfectFifth.
  ///
  /// In en, this message translates to:
  /// **'Perfect 5th'**
  String get intervalPerfectFifth;

  /// No description provided for @intervalMinorSixth.
  ///
  /// In en, this message translates to:
  /// **'Minor 6th'**
  String get intervalMinorSixth;

  /// No description provided for @intervalMajorSixth.
  ///
  /// In en, this message translates to:
  /// **'Major 6th'**
  String get intervalMajorSixth;

  /// No description provided for @intervalMinorSeventh.
  ///
  /// In en, this message translates to:
  /// **'Minor 7th'**
  String get intervalMinorSeventh;

  /// No description provided for @intervalMajorSeventh.
  ///
  /// In en, this message translates to:
  /// **'Major 7th'**
  String get intervalMajorSeventh;

  /// No description provided for @intervalOctave.
  ///
  /// In en, this message translates to:
  /// **'Octave'**
  String get intervalOctave;

  /// No description provided for @intervalsRules.
  ///
  /// In en, this message translates to:
  /// **'Each round has {questions} intervals, with the lower note first. It passes with {percent}% or more.'**
  String intervalsRules(int questions, int percent);

  /// No description provided for @intervalsLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level} of {total}'**
  String intervalsLevel(int level, int total);

  /// No description provided for @intervalsMore.
  ///
  /// In en, this message translates to:
  /// **'Pass a round to add more intervals.'**
  String get intervalsMore;

  /// No description provided for @startRound.
  ///
  /// In en, this message translates to:
  /// **'Start round'**
  String get startRound;

  /// No description provided for @intervalQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which interval is this?'**
  String get intervalQuestion;

  /// No description provided for @earHint.
  ///
  /// In en, this message translates to:
  /// **'Turn up your media volume. Listen as often as you need.'**
  String get earHint;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// No description provided for @intervalCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct! It\'s the {interval}.'**
  String intervalCorrect(String interval);

  /// No description provided for @intervalWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. It was the {interval}.'**
  String intervalWrong(String interval);

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextQuestion;

  /// No description provided for @seeResults.
  ///
  /// In en, this message translates to:
  /// **'See results'**
  String get seeResults;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String questionOf(int number, int total);

  /// No description provided for @optionCorrect.
  ///
  /// In en, this message translates to:
  /// **'right answer'**
  String get optionCorrect;

  /// No description provided for @optionWrong.
  ///
  /// In en, this message translates to:
  /// **'your answer, wrong'**
  String get optionWrong;

  /// No description provided for @chordMajor.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get chordMajor;

  /// No description provided for @chordMinor.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get chordMinor;

  /// No description provided for @chordDiminished.
  ///
  /// In en, this message translates to:
  /// **'Diminished'**
  String get chordDiminished;

  /// No description provided for @chordAugmented.
  ///
  /// In en, this message translates to:
  /// **'Augmented'**
  String get chordAugmented;

  /// No description provided for @chordsRules.
  ///
  /// In en, this message translates to:
  /// **'Each round has {questions} chords, with their three notes played together. It passes with {percent}% or more.'**
  String chordsRules(int questions, int percent);

  /// No description provided for @chordsQualities.
  ///
  /// In en, this message translates to:
  /// **'Chord qualities'**
  String get chordsQualities;

  /// No description provided for @chordQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which chord quality is this?'**
  String get chordQuestion;

  /// No description provided for @chordCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct! The chord is {quality}.'**
  String chordCorrect(String quality);

  /// No description provided for @chordWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. The chord was {quality}.'**
  String chordWrong(String quality);

  /// No description provided for @pathTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson path'**
  String get pathTitle;

  /// No description provided for @lessonCurrent.
  ///
  /// In en, this message translates to:
  /// **'Continue here'**
  String get lessonCurrent;

  /// No description provided for @lessonLocked.
  ///
  /// In en, this message translates to:
  /// **'Complete {unit} to unlock'**
  String lessonLocked(String unit);

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson locked'**
  String get lockedTitle;

  /// No description provided for @lockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete {unit} to unlock this lesson.'**
  String lockedMessage(String unit);

  /// No description provided for @lockedUnknownMessage.
  ///
  /// In en, this message translates to:
  /// **'Your progress is needed to open this lesson. Check your connection and try again.'**
  String get lockedUnknownMessage;

  /// No description provided for @dailyGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached'**
  String get dailyGoalReached;

  /// No description provided for @challengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get challengeTitle;

  /// No description provided for @challengeRules.
  ///
  /// In en, this message translates to:
  /// **'{notes} notes in {seconds} seconds. Answer them all with {percent}% or more for +{xp} XP.'**
  String challengeRules(int notes, int seconds, int percent, int xp);

  /// No description provided for @challengeStart.
  ///
  /// In en, this message translates to:
  /// **'Start challenge'**
  String get challengeStart;

  /// No description provided for @challengeDone.
  ///
  /// In en, this message translates to:
  /// **'Completed today. Come back tomorrow for a new one.'**
  String get challengeDone;

  /// No description provided for @challengeNoteOf.
  ///
  /// In en, this message translates to:
  /// **'Note {number} of {total}'**
  String challengeNoteOf(int number, int total);

  /// No description provided for @challengeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge completed!'**
  String get challengeCompleted;

  /// No description provided for @challengeAlreadyRewarded.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge reward was already earned.'**
  String get challengeAlreadyRewarded;

  /// No description provided for @challengeNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'To earn the reward, answer all {notes} notes with {percent}% or more.'**
  String challengeNotCompleted(int notes, int percent);

  /// No description provided for @resultsChallengeReward.
  ///
  /// In en, this message translates to:
  /// **'Includes the {xp} XP daily challenge reward'**
  String resultsChallengeReward(int xp);

  /// No description provided for @debugUnlockAll.
  ///
  /// In en, this message translates to:
  /// **'Debug: unlock all lessons'**
  String get debugUnlockAll;

  /// No description provided for @rankingWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get rankingWeekTitle;

  /// No description provided for @rankingWeekNote.
  ///
  /// In en, this message translates to:
  /// **'XP earned this week. A new week starts Monday at 00:00 UTC.'**
  String get rankingWeekNote;

  /// No description provided for @rankingYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String rankingYou(String name);

  /// No description provided for @rankingXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String rankingXp(int xp);

  /// No description provided for @rankingPosition.
  ///
  /// In en, this message translates to:
  /// **'Position {rank}'**
  String rankingPosition(int rank);

  /// No description provided for @rankingRowLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading XP…'**
  String get rankingRowLoading;

  /// No description provided for @rankingRowUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load XP'**
  String get rankingRowUnavailable;

  /// No description provided for @rankingNoFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'No friends yet'**
  String get rankingNoFriendsTitle;

  /// No description provided for @rankingNoFriendsMessage.
  ///
  /// In en, this message translates to:
  /// **'Share your friend code or add a friend with theirs to compare your week.'**
  String get rankingNoFriendsMessage;

  /// No description provided for @friendsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your friends'**
  String get friendsErrorTitle;

  /// No description provided for @connectionRetryMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get connectionRetryMessage;

  /// No description provided for @friendsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a connection to check your friends…'**
  String get friendsWaiting;

  /// No description provided for @friendCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your friend code'**
  String get friendCodeTitle;

  /// No description provided for @friendCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Share it so others can send you a request.'**
  String get friendCodeHint;

  /// No description provided for @friendCodeSpoken.
  ///
  /// In en, this message translates to:
  /// **'Your friend code: {code}'**
  String friendCodeSpoken(String code);

  /// No description provided for @friendCodeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get friendCodeCopy;

  /// No description provided for @friendCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get friendCodeCopied;

  /// No description provided for @addFriendTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a friend'**
  String get addFriendTitle;

  /// No description provided for @addFriendLabel.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s code'**
  String get addFriendLabel;

  /// No description provided for @addFriendHelper.
  ///
  /// In en, this message translates to:
  /// **'{length} letters and numbers'**
  String addFriendHelper(int length);

  /// No description provided for @addFriendSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get addFriendSubmit;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {name}.'**
  String requestSent(String name);

  /// No description provided for @requestsIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Friend requests'**
  String get requestsIncomingTitle;

  /// No description provided for @requestsOutgoingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent requests'**
  String get requestsOutgoingTitle;

  /// No description provided for @requestPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get requestPending;

  /// No description provided for @requestAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get requestAccept;

  /// No description provided for @requestDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get requestDecline;

  /// No description provided for @requestCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get requestCancel;

  /// No description provided for @friendRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String friendRemove(String name);

  /// No description provided for @friendRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String friendRemoveTitle(String name);

  /// No description provided for @friendRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see each other\'s weekly XP any more.'**
  String get friendRemoveMessage;

  /// No description provided for @friendRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get friendRemoveConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @friendErrorCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'A friend code has {length} letters and numbers, without 0, O, 1, I or L.'**
  String friendErrorCodeFormat(int length);

  /// No description provided for @friendErrorOwnCode.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own code.'**
  String get friendErrorOwnCode;

  /// No description provided for @friendErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'No one has that code. Check it and try again.'**
  String get friendErrorNotFound;

  /// No description provided for @friendErrorAlreadyFriends.
  ///
  /// In en, this message translates to:
  /// **'You\'re already friends.'**
  String get friendErrorAlreadyFriends;

  /// No description provided for @friendErrorAlreadySent.
  ///
  /// In en, this message translates to:
  /// **'You already sent that person a request.'**
  String get friendErrorAlreadySent;

  /// No description provided for @friendErrorAlreadyReceived.
  ///
  /// In en, this message translates to:
  /// **'That person already sent you a request. Accept it above.'**
  String get friendErrorAlreadyReceived;

  /// No description provided for @friendErrorLimit.
  ///
  /// In en, this message translates to:
  /// **'You reached the limit of {limit} friends and sent requests.'**
  String friendErrorLimit(int limit);

  /// No description provided for @friendErrorFull.
  ///
  /// In en, this message translates to:
  /// **'You already have {limit} friends, the most allowed.'**
  String friendErrorFull(int limit);

  /// No description provided for @friendErrorNotReady.
  ///
  /// In en, this message translates to:
  /// **'Your profile or friend list isn\'t ready yet.'**
  String get friendErrorNotReady;

  /// No description provided for @friendErrorRejected.
  ///
  /// In en, this message translates to:
  /// **'That couldn\'t be done. It may have just changed; check your list and try again.'**
  String get friendErrorRejected;

  /// No description provided for @statsUnitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get statsUnitsTitle;

  /// No description provided for @statsPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get statsPracticeTitle;

  /// No description provided for @statsAnswers.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {attempts} correct · {percent}%'**
  String statsAnswers(int correct, int attempts, int percent);

  /// No description provided for @statsNoAnswers.
  ///
  /// In en, this message translates to:
  /// **'Not practiced yet'**
  String get statsNoAnswers;

  /// No description provided for @statsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No statistics yet'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Finish a round to see your accuracy and weak spots.'**
  String get statsEmptyMessage;

  /// No description provided for @statsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your statistics'**
  String get statsErrorTitle;

  /// No description provided for @weakSpotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak spots'**
  String get weakSpotsTitle;

  /// No description provided for @weakSpotsRule.
  ///
  /// In en, this message translates to:
  /// **'Answered at least {attempts} times with less than {percent}% correct.'**
  String weakSpotsRule(int attempts, int percent);

  /// No description provided for @weakSpotsNone.
  ///
  /// In en, this message translates to:
  /// **'No weak spots right now. Well done!'**
  String get weakSpotsNone;

  /// No description provided for @weakSpotsNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing: there are not enough answers yet to find weak spots.'**
  String get weakSpotsNotEnough;

  /// No description provided for @weakSpotReading.
  ///
  /// In en, this message translates to:
  /// **'{note} · {clef} clef'**
  String weakSpotReading(String note, String clef);

  /// No description provided for @weakSpotInterval.
  ///
  /// In en, this message translates to:
  /// **'Interval: {name}'**
  String weakSpotInterval(String name);

  /// No description provided for @weakSpotChord.
  ///
  /// In en, this message translates to:
  /// **'Chord: {name}'**
  String weakSpotChord(String name);

  /// No description provided for @weakSpotConfused.
  ///
  /// In en, this message translates to:
  /// **'Often answered: {answer}'**
  String weakSpotConfused(String answer);

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, XP, streak, lesson progress, statistics, friend code, friends and requests. It can\'t be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm.'**
  String get deleteAccountPassword;

  /// No description provided for @deleteAccountSubmit.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountSubmit;

  /// No description provided for @deleteAccountProgress.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account. Don\'t close the app.'**
  String get deleteAccountProgress;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteAccountPartial.
  ///
  /// In en, this message translates to:
  /// **'The deletion didn\'t finish, and some data may already be gone. Check your connection and try again.'**
  String get deleteAccountPartial;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeleted;

  /// No description provided for @freePracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free practice'**
  String get freePracticeTitle;

  /// No description provided for @melodyTitle.
  ///
  /// In en, this message translates to:
  /// **'Melody'**
  String get melodyTitle;

  /// No description provided for @melodyCardSummary.
  ///
  /// In en, this message translates to:
  /// **'Read and play short pieces. Always open; no XP.'**
  String get melodyCardSummary;

  /// No description provided for @pieceOdeToJoy.
  ///
  /// In en, this message translates to:
  /// **'Ode to Joy'**
  String get pieceOdeToJoy;

  /// No description provided for @pieceOdeToJoyCredit.
  ///
  /// In en, this message translates to:
  /// **'Ludwig van Beethoven · simple version'**
  String get pieceOdeToJoyCredit;

  /// No description provided for @melodyListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get melodyListen;

  /// No description provided for @melodyStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get melodyStop;

  /// No description provided for @melodyListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get melodyListening;

  /// No description provided for @melodyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Play the marked note. Take your time.'**
  String get melodyPrompt;

  /// No description provided for @melodyStaffLine.
  ///
  /// In en, this message translates to:
  /// **'Treble clef music, line {number} of {total}'**
  String melodyStaffLine(int number, int total);

  /// No description provided for @melodyStaffCurrentLine.
  ///
  /// In en, this message translates to:
  /// **'Treble clef music, line {number} of {total}, with the marked note'**
  String melodyStaffCurrentLine(int number, int total);

  /// No description provided for @melodyQuitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this piece?'**
  String get melodyQuitTitle;

  /// No description provided for @melodyQuitMessage.
  ///
  /// In en, this message translates to:
  /// **'Next time you\'ll start from the beginning.'**
  String get melodyQuitMessage;

  /// No description provided for @melodyDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Piece finished'**
  String get melodyDoneTitle;

  /// No description provided for @melodyFirstTry.
  ///
  /// In en, this message translates to:
  /// **'Right on the first try: {correct} of {total} notes'**
  String melodyFirstTry(int correct, int total);

  /// No description provided for @melodyMistakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No mistakes} =1{1 mistake} other{{count} mistakes}}'**
  String melodyMistakes(int count);

  /// No description provided for @melodyNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'This is free practice: nothing is saved and it doesn\'t count for your streak.'**
  String get melodyNothingSaved;

  /// No description provided for @melodyListIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick a piece to hear it and play it note by note.'**
  String get melodyListIntro;

  /// No description provided for @melodyDetails.
  ///
  /// In en, this message translates to:
  /// **'{bars} bars · {time} · {signs}'**
  String melodyDetails(int bars, String time, String signs);

  /// No description provided for @melodyNaturalsOnly.
  ///
  /// In en, this message translates to:
  /// **'natural notes only'**
  String get melodyNaturalsOnly;

  /// No description provided for @melodyKeyOneSharp.
  ///
  /// In en, this message translates to:
  /// **'F sharp in the key signature'**
  String get melodyKeyOneSharp;

  /// No description provided for @melodyWithAccidentals.
  ///
  /// In en, this message translates to:
  /// **'sharps and flats'**
  String get melodyWithAccidentals;

  /// No description provided for @melodyBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to pieces'**
  String get melodyBackToList;

  /// No description provided for @pieceLanternPath.
  ///
  /// In en, this message translates to:
  /// **'The Lantern Path'**
  String get pieceLanternPath;

  /// No description provided for @pieceOverTheRidge.
  ///
  /// In en, this message translates to:
  /// **'Over the Ridge'**
  String get pieceOverTheRidge;

  /// No description provided for @pieceOriginalCredit.
  ///
  /// In en, this message translates to:
  /// **'NoteGym original · composed with AI'**
  String get pieceOriginalCredit;

  /// No description provided for @pieceMorningMood.
  ///
  /// In en, this message translates to:
  /// **'Morning Mood'**
  String get pieceMorningMood;

  /// No description provided for @pieceMorningMoodCredit.
  ///
  /// In en, this message translates to:
  /// **'Edvard Grieg · opening theme, simple version'**
  String get pieceMorningMoodCredit;

  /// No description provided for @pieceMinuetInG.
  ///
  /// In en, this message translates to:
  /// **'Minuet in G'**
  String get pieceMinuetInG;

  /// No description provided for @pieceMinuetInGCredit.
  ///
  /// In en, this message translates to:
  /// **'Christian Petzold · first part, simple version'**
  String get pieceMinuetInGCredit;

  /// No description provided for @pieceMountainKing.
  ///
  /// In en, this message translates to:
  /// **'In the Hall of the Mountain King'**
  String get pieceMountainKing;

  /// No description provided for @pieceMountainKingCredit.
  ///
  /// In en, this message translates to:
  /// **'Edvard Grieg · main theme, simple version'**
  String get pieceMountainKingCredit;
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
