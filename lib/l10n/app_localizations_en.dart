// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NoteGym';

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
  String get loginTitle => 'Log in';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get registerTitle => 'Create account';

  @override
  String get noteReadingTitle => 'Note reading';

  @override
  String get intervalsTitle => 'Intervals';

  @override
  String get intervalsSummary => 'Recognize intervals by ear';

  @override
  String get chordsTitle => 'Chords';

  @override
  String get chordsSummary => 'Recognize chord quality by ear';

  @override
  String get resultsTitle => 'Round results';

  @override
  String get backToLearn => 'Back to Learn';

  @override
  String get rankingTitle => 'Friends and ranking';

  @override
  String get profileTitle => 'Profile and stats';

  @override
  String get notFoundTitle => 'Screen not found';

  @override
  String get notFoundMessage => 'This screen doesn\'t exist.';

  @override
  String get loginSubtitle => 'Train your music reading and your ear';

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

  @override
  String get unitTreble => 'Treble clef';

  @override
  String get unitBass => 'Bass clef';

  @override
  String get unitAccidentals => 'Accidentals';

  @override
  String get unitCompleted => 'Completed';

  @override
  String unitRounds(int done, int total) {
    return 'Passing rounds: $done of $total';
  }

  @override
  String readingRules(int seconds, int percent, int answers) {
    return 'Rounds last $seconds seconds. A round passes with $percent% or more and at least $answers answers.';
  }

  @override
  String get readingTrebleSummary => 'Notes from C4 to A5';

  @override
  String get readingBassSummary => 'Notes from E2 to C4';

  @override
  String get readingAccidentalsSummary => 'Sharps and flats in both clefs';

  @override
  String get readingQuestion => 'Which note is this?';

  @override
  String readingScore(int score, int run) {
    return 'Correct: $score · In a row: $run';
  }

  @override
  String secondsLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds left',
      one: '1 second left',
    );
    return '$_temp0';
  }

  @override
  String answerCorrect(String note) {
    return 'Correct! It\'s $note.';
  }

  @override
  String answerWrong(String note) {
    return 'Not quite. It was $note.';
  }

  @override
  String get playWithoutSound => 'Play without sound';

  @override
  String get pausedTitle => 'Paused';

  @override
  String get resume => 'Resume';

  @override
  String get quitTitle => 'Quit this round?';

  @override
  String get quitMessage => 'This round won\'t be saved.';

  @override
  String get quitCancel => 'Keep playing';

  @override
  String get quitConfirm => 'Quit';

  @override
  String totalXp(int xp) {
    return '$xp XP';
  }

  @override
  String streakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String dailyGoal(int xp, int goal) {
    return 'Today: $xp of $goal XP';
  }

  @override
  String weekXp(int xp) {
    return 'This week: $xp XP';
  }

  @override
  String get progressErrorTitle => 'Couldn\'t load your progress';

  @override
  String get progressErrorMessage =>
      'You can still practice. Try again to see your progress.';

  @override
  String get progressMissingTitle => 'No progress yet';

  @override
  String get progressMissingMessage =>
      'Your profile isn\'t ready. Check your connection and try again.';

  @override
  String get resultsEmptyTitle => 'No results yet';

  @override
  String get resultsEmptyMessage => 'Finish a round to see your results.';

  @override
  String resultsXp(int xp) {
    return '+$xp XP';
  }

  @override
  String resultsBonus(int xp) {
    return 'Includes a $xp XP accuracy bonus';
  }

  @override
  String resultsXpCap(int xp) {
    return '$xp XP is the most one round can earn';
  }

  @override
  String resultsScore(int correct, int answered) {
    return '$correct of $answered correct';
  }

  @override
  String resultsAccuracy(int percent) {
    return 'Accuracy: $percent%';
  }

  @override
  String get resultsPassed => 'This round passed.';

  @override
  String resultsUnit(String unit, String status) {
    return '$unit: $status';
  }

  @override
  String resultsNotPassed(int percent, int answers) {
    return 'To count toward the unit, get $percent% or more with at least $answers answers.';
  }

  @override
  String get playAgain => 'Play again';

  @override
  String get saving => 'Saving…';

  @override
  String get saveSynced => 'Progress saved';

  @override
  String get saveWaiting =>
      'Saved on this phone. It will sync when you\'re online.';

  @override
  String get saveFailed => 'Couldn\'t save this round.';

  @override
  String get saveNothing => 'No answers, so nothing was saved.';

  @override
  String get intervalMinorSecond => 'Minor 2nd';

  @override
  String get intervalMajorSecond => 'Major 2nd';

  @override
  String get intervalMinorThird => 'Minor 3rd';

  @override
  String get intervalMajorThird => 'Major 3rd';

  @override
  String get intervalPerfectFourth => 'Perfect 4th';

  @override
  String get intervalTritone => 'Tritone';

  @override
  String get intervalPerfectFifth => 'Perfect 5th';

  @override
  String get intervalMinorSixth => 'Minor 6th';

  @override
  String get intervalMajorSixth => 'Major 6th';

  @override
  String get intervalMinorSeventh => 'Minor 7th';

  @override
  String get intervalMajorSeventh => 'Major 7th';

  @override
  String get intervalOctave => 'Octave';

  @override
  String intervalsRules(int questions, int percent) {
    return 'Each round has $questions intervals, with the lower note first. It passes with $percent% or more.';
  }

  @override
  String intervalsLevel(int level, int total) {
    return 'Level $level of $total';
  }

  @override
  String get intervalsMore => 'Pass a round to add more intervals.';

  @override
  String get startRound => 'Start round';

  @override
  String get intervalQuestion => 'Which interval is this?';

  @override
  String get earHint =>
      'Turn up your media volume. Listen as often as you need.';

  @override
  String get replay => 'Replay';

  @override
  String intervalCorrect(String interval) {
    return 'Correct! It\'s the $interval.';
  }

  @override
  String intervalWrong(String interval) {
    return 'Not quite. It was the $interval.';
  }

  @override
  String get nextQuestion => 'Next';

  @override
  String get seeResults => 'See results';

  @override
  String questionOf(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String get optionCorrect => 'right answer';

  @override
  String get optionWrong => 'your answer, wrong';

  @override
  String get chordMajor => 'Major';

  @override
  String get chordMinor => 'Minor';

  @override
  String get chordDiminished => 'Diminished';

  @override
  String get chordAugmented => 'Augmented';

  @override
  String chordsRules(int questions, int percent) {
    return 'Each round has $questions chords, with their three notes played together. It passes with $percent% or more.';
  }

  @override
  String get chordsQualities => 'Chord qualities';

  @override
  String get chordQuestion => 'Which chord quality is this?';

  @override
  String chordCorrect(String quality) {
    return 'Correct! The chord is $quality.';
  }

  @override
  String chordWrong(String quality) {
    return 'Not quite. The chord was $quality.';
  }

  @override
  String get pathTitle => 'Lesson path';

  @override
  String get lessonCurrent => 'Continue here';

  @override
  String lessonLocked(String unit) {
    return 'Complete $unit to unlock';
  }

  @override
  String get lockedTitle => 'Lesson locked';

  @override
  String lockedMessage(String unit) {
    return 'Complete $unit to unlock this lesson.';
  }

  @override
  String get lockedUnknownMessage =>
      'Your progress is needed to open this lesson. Check your connection and try again.';

  @override
  String get dailyGoalReached => 'Daily goal reached';

  @override
  String get challengeTitle => 'Daily challenge';

  @override
  String challengeRules(int notes, int seconds, int percent, int xp) {
    return '$notes notes in $seconds seconds. Answer them all with $percent% or more for +$xp XP.';
  }

  @override
  String get challengeStart => 'Start challenge';

  @override
  String get challengeDone =>
      'Completed today. Come back tomorrow for a new one.';

  @override
  String challengeNoteOf(int number, int total) {
    return 'Note $number of $total';
  }

  @override
  String get challengeCompleted => 'Daily challenge completed!';

  @override
  String get challengeAlreadyRewarded =>
      'Today\'s challenge reward was already earned.';

  @override
  String challengeNotCompleted(int notes, int percent) {
    return 'To earn the reward, answer all $notes notes with $percent% or more.';
  }

  @override
  String resultsChallengeReward(int xp) {
    return 'Includes the $xp XP daily challenge reward';
  }

  @override
  String get debugUnlockAll => 'Debug: unlock all lessons';

  @override
  String get rankingWeekTitle => 'This week';

  @override
  String get rankingWeekNote =>
      'XP earned this week. A new week starts Monday at 00:00 UTC.';

  @override
  String rankingYou(String name) {
    return '$name (you)';
  }

  @override
  String rankingXp(int xp) {
    return '$xp XP';
  }

  @override
  String rankingPosition(int rank) {
    return 'Position $rank';
  }

  @override
  String get rankingRowLoading => 'Loading XP…';

  @override
  String get rankingRowUnavailable => 'Couldn\'t load XP';

  @override
  String get rankingNoFriendsTitle => 'No friends yet';

  @override
  String get rankingNoFriendsMessage =>
      'Share your friend code or add a friend with theirs to compare your week.';

  @override
  String get friendsErrorTitle => 'Couldn\'t load your friends';

  @override
  String get connectionRetryMessage => 'Check your connection and try again.';

  @override
  String get friendsWaiting =>
      'Waiting for a connection to check your friends…';

  @override
  String get friendCodeTitle => 'Your friend code';

  @override
  String get friendCodeHint => 'Share it so others can send you a request.';

  @override
  String friendCodeSpoken(String code) {
    return 'Your friend code: $code';
  }

  @override
  String get friendCodeCopy => 'Copy code';

  @override
  String get friendCodeCopied => 'Code copied';

  @override
  String get addFriendTitle => 'Add a friend';

  @override
  String get addFriendLabel => 'Friend\'s code';

  @override
  String addFriendHelper(int length) {
    return '$length letters and numbers';
  }

  @override
  String get addFriendSubmit => 'Send request';

  @override
  String requestSent(String name) {
    return 'Request sent to $name.';
  }

  @override
  String get requestsIncomingTitle => 'Friend requests';

  @override
  String get requestsOutgoingTitle => 'Sent requests';

  @override
  String get requestPending => 'Waiting for an answer';

  @override
  String get requestAccept => 'Accept';

  @override
  String get requestDecline => 'Decline';

  @override
  String get requestCancel => 'Cancel request';

  @override
  String friendRemove(String name) {
    return 'Remove $name';
  }

  @override
  String friendRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get friendRemoveMessage =>
      'You won\'t see each other\'s weekly XP any more.';

  @override
  String get friendRemoveConfirm => 'Remove';

  @override
  String get cancel => 'Cancel';

  @override
  String friendErrorCodeFormat(int length) {
    return 'A friend code has $length letters and numbers, without 0, O, 1, I or L.';
  }

  @override
  String get friendErrorOwnCode => 'That\'s your own code.';

  @override
  String get friendErrorNotFound =>
      'No one has that code. Check it and try again.';

  @override
  String get friendErrorAlreadyFriends => 'You\'re already friends.';

  @override
  String get friendErrorAlreadySent =>
      'You already sent that person a request.';

  @override
  String get friendErrorAlreadyReceived =>
      'That person already sent you a request. Accept it above.';

  @override
  String friendErrorLimit(int limit) {
    return 'You reached the limit of $limit friends and sent requests.';
  }

  @override
  String friendErrorFull(int limit) {
    return 'You already have $limit friends, the most allowed.';
  }

  @override
  String get friendErrorNotReady =>
      'Your profile or friend list isn\'t ready yet.';

  @override
  String get friendErrorRejected =>
      'That couldn\'t be done. It may have just changed; check your list and try again.';

  @override
  String get statsUnitsTitle => 'Lessons';

  @override
  String get statsPracticeTitle => 'Accuracy';

  @override
  String statsAnswers(int correct, int attempts, int percent) {
    return '$correct of $attempts correct · $percent%';
  }

  @override
  String get statsNoAnswers => 'Not practiced yet';

  @override
  String get statsEmptyTitle => 'No statistics yet';

  @override
  String get statsEmptyMessage =>
      'Finish a round to see your accuracy and weak spots.';

  @override
  String get statsErrorTitle => 'Couldn\'t load your statistics';

  @override
  String get weakSpotsTitle => 'Weak spots';

  @override
  String weakSpotsRule(int attempts, int percent) {
    return 'Answered at least $attempts times with less than $percent% correct.';
  }

  @override
  String get weakSpotsNone => 'No weak spots right now. Well done!';

  @override
  String get weakSpotsNotEnough =>
      'Keep practicing: there are not enough answers yet to find weak spots.';

  @override
  String weakSpotReading(String note, String clef) {
    return '$note · $clef clef';
  }

  @override
  String weakSpotInterval(String name) {
    return 'Interval: $name';
  }

  @override
  String weakSpotChord(String name) {
    return 'Chord: $name';
  }

  @override
  String weakSpotConfused(String answer) {
    return 'Often answered: $answer';
  }

  @override
  String get accountTitle => 'Account';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountWarning =>
      'This permanently deletes your account, XP, streak, lesson progress, statistics, friend code, friends and requests. It can\'t be undone.';

  @override
  String get deleteAccountPassword => 'Enter your password to confirm.';

  @override
  String get deleteAccountSubmit => 'Delete my account';

  @override
  String get deleteAccountProgress =>
      'Deleting your account. Don\'t close the app.';

  @override
  String get deleteAccountWrongPassword => 'Incorrect password.';

  @override
  String get deleteAccountPartial =>
      'The deletion didn\'t finish, and some data may already be gone. Check your connection and try again.';

  @override
  String get accountDeleted => 'Your account was deleted.';

  @override
  String get freePracticeTitle => 'Free practice';

  @override
  String get melodyTitle => 'Melody';

  @override
  String get melodyCardSummary =>
      'Read and play short pieces. Always open; no XP.';

  @override
  String get pieceOdeToJoy => 'Ode to Joy';

  @override
  String get pieceOdeToJoyCredit => 'Ludwig van Beethoven · simple version';

  @override
  String get melodyListen => 'Listen';

  @override
  String get melodyStop => 'Stop';

  @override
  String get melodyListening => 'Listening…';

  @override
  String get melodyPrompt => 'Play the marked note. Take your time.';

  @override
  String melodyStaffLine(int number, int total) {
    return 'Treble clef music, line $number of $total';
  }

  @override
  String melodyStaffCurrentLine(int number, int total) {
    return 'Treble clef music, line $number of $total, with the marked note';
  }

  @override
  String get melodyQuitTitle => 'Leave this piece?';

  @override
  String get melodyQuitMessage => 'Next time you\'ll start from the beginning.';

  @override
  String get melodyDoneTitle => 'Piece finished';

  @override
  String melodyFirstTry(int correct, int total) {
    return 'Right on the first try: $correct of $total notes';
  }

  @override
  String melodyMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
      zero: 'No mistakes',
    );
    return '$_temp0';
  }

  @override
  String get melodyNothingSaved =>
      'This is free practice: nothing is saved and it doesn\'t count for your streak.';

  @override
  String get melodyListIntro =>
      'Pick a piece to hear it and play it note by note.';

  @override
  String melodyDetails(int bars, String time, String signs) {
    return '$bars bars · $time · $signs';
  }

  @override
  String get melodyNaturalsOnly => 'natural notes only';

  @override
  String get melodyKeyOneSharp => 'F sharp in the key signature';

  @override
  String get melodyWithAccidentals => 'sharps and flats';

  @override
  String get melodyBackToList => 'Back to pieces';

  @override
  String get pieceLanternPath => 'The Lantern Path';

  @override
  String get pieceOverTheRidge => 'Over the Ridge';

  @override
  String get pieceOriginalCredit => 'NoteGym original · composed with AI';

  @override
  String get pieceMorningMood => 'Morning Mood';

  @override
  String get pieceMorningMoodCredit =>
      'Edvard Grieg · opening theme, simple version';

  @override
  String get pieceMinuetInG => 'Minuet in G';

  @override
  String get pieceMinuetInGCredit =>
      'Christian Petzold · first part, simple version';

  @override
  String get pieceMountainKing => 'In the Hall of the Mountain King';

  @override
  String get pieceMountainKingCredit =>
      'Edvard Grieg · main theme, simple version';
}
