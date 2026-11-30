import 'package:final_proyect/core/music/pitch.dart';

/// Intervals up to an octave, smallest first.
enum MusicInterval {
  minorSecond('m2', 1),
  majorSecond('M2', 2),
  minorThird('m3', 3),
  majorThird('M3', 4),
  perfectFourth('P4', 5),
  tritone('TT', 6),
  perfectFifth('P5', 7),
  minorSixth('m6', 8),
  majorSixth('M6', 9),
  minorSeventh('m7', 10),
  majorSeventh('M7', 11),
  octave('P8', 12);

  const MusicInterval(this.id, this.semitones);

  /// Language-neutral, as used in skill IDs.
  final String id;
  final int semitones;

  /// The note this interval above [root]. Spelled as a piano key, which is
  /// enough to play it.
  Pitch above(Pitch root) => Pitch.fromMidi(root.midi + semitones);
}
