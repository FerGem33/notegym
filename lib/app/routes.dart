/// Route paths. Use these instead of string literals.
abstract final class Routes {
  /// Shown while the saved session loads.
  static const splash = '/splash';

  static const login = '/login';
  static const register = '/login/register';
  static const resetPassword = '/login/reset-password';

  static const learn = '/learn';
  static const noteReading = '/learn/note-reading';

  /// Free practice's list of pieces: never locked.
  static const melody = '/learn/melody';

  static String melodyPiece(String id) => '$melody/$id';

  /// Introduces a reading lesson; [content] is a `ReadingContent` name.
  static String readingLesson(String content) => '$noteReading/$content';

  static String noteRound(String content) => '${readingLesson(content)}/round';
  static const dailyChallenge = '/learn/daily-challenge';
  static const intervals = '/learn/intervals';
  static const intervalRound = '/learn/intervals/round';
  static const chords = '/learn/chords';
  static const chordRound = '/learn/chords/round';
  static const results = '/learn/results';

  static const ranking = '/ranking';
  static const profile = '/profile';
  static const deleteAccount = '/profile/delete-account';

  /// Debug builds only.
  static const musicDemo = '/profile/music-demo';
}
