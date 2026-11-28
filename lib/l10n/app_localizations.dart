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

  /// No description provided for @previewNote.
  ///
  /// In en, this message translates to:
  /// **'Temporary button to preview the app. Accounts are not available yet.'**
  String get previewNote;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// No description provided for @loginPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Signing in with email and password will be here.'**
  String get loginPlaceholder;

  /// No description provided for @loginPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview the app'**
  String get loginPreview;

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

  /// No description provided for @registerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'You will create your account here.'**
  String get registerPlaceholder;

  /// No description provided for @registerBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get registerBackToLogin;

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

  /// No description provided for @profileOpenLogin.
  ///
  /// In en, this message translates to:
  /// **'Open log in screen'**
  String get profileOpenLogin;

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
