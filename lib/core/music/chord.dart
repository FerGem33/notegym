import 'package:final_proyect/core/music/pitch.dart';

/// The triads practiced by ear, in the order of the answer buttons.
enum ChordQuality {
  major('maj', [0, 4, 7]),
  minor('min', [0, 3, 7]),
  diminished('dim', [0, 3, 6]),
  augmented('aug', [0, 4, 8]);

  const ChordQuality(this.id, this.semitones);

  /// Language-neutral, as used in skill IDs.
  final String id;

  /// Each note's distance above the root, which is the lowest note.
  final List<int> semitones;

  /// The chord on [root], in root position, lowest first. Spelled as piano
  /// keys, which is enough to play it.
  List<Pitch> on(Pitch root) => [
    for (final distance in semitones) Pitch.fromMidi(root.midi + distance),
  ];
}
