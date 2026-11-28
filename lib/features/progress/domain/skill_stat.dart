/// Language-neutral skill IDs. firestore.rules accepts exactly these forms.
abstract final class SkillIds {
  static const intervals = [
    'm2', 'M2', 'm3', 'M3', 'P4', 'TT', //
    'P5', 'm6', 'M6', 'm7', 'M7', 'P8',
  ];
  static const chords = ['maj', 'min', 'dim', 'aug'];

  /// A clef and a note: letter, optional `s` (sharp) or `b` (flat), octave.
  /// For example `read_treble_A4` or `read_bass_Bb2`.
  static final _reading = RegExp(r'^read_(treble|bass)_[A-G][sb]?[2-5]$');

  static String interval(String id) => 'interval_$id';
  static String chord(String id) => 'chord_$id';

  /// The wrong answers that can be counted for [skillId]; empty for reading.
  static List<String> answersFor(String skillId) {
    if (skillId.startsWith('interval_')) return intervals;
    if (skillId.startsWith('chord_')) return chords;
    return const [];
  }

  static bool isValid(String skillId) {
    if (_reading.hasMatch(skillId)) return true;
    final answers = answersFor(skillId);
    return answers.any((answer) => skillId.endsWith('_$answer')) &&
        skillId.split('_').length == 2;
  }
}

/// Accumulated results for one skill.
class SkillStat {
  const SkillStat({
    required this.skillId,
    required this.attempts,
    required this.correct,
    this.confusions = const {},
    this.updatedAt,
  });

  final String skillId;
  final int attempts;
  final int correct;

  /// Wrong answer ID to times chosen (intervals and chords).
  final Map<String, int> confusions;

  /// Null while the server time is pending.
  final DateTime? updatedAt;
}
