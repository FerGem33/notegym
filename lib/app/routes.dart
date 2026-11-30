/// Route paths. Use these instead of string literals.
abstract final class Routes {
  /// Shown while the saved session loads.
  static const splash = '/splash';

  static const login = '/login';
  static const register = '/login/register';
  static const resetPassword = '/login/reset-password';

  static const learn = '/learn';
  static const noteReading = '/learn/note-reading';

  /// A note reading round; [content] is a `ReadingContent` name.
  static String noteRound(String content) => '$noteReading/$content';
  static const intervals = '/learn/intervals';
  static const intervalRound = '/learn/intervals/round';
  static const chords = '/learn/chords';
  static const chordRound = '/learn/chords/round';
  static const results = '/learn/results';

  static const ranking = '/ranking';
  static const profile = '/profile';

  /// Debug builds only.
  static const componentGallery = '/profile/components';
  static const musicDemo = '/profile/music-demo';
}
