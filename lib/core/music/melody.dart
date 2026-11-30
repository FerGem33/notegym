/// Written melodies: pitches with their rhythm. Pure Dart.
library;

import 'package:final_proyect/core/music/pitch.dart';

/// How long a note lasts, counted in eighth notes.
enum NoteValue {
  eighth(1),
  quarter(2),
  dottedQuarter(3),
  half(4),
  dottedHalf(6);

  const NoteValue(this.eighths);

  final int eighths;

  bool get isDotted => this == dottedQuarter || this == dottedHalf;
  bool get hasOpenHead => this == half || this == dottedHalf;
}

/// The key signatures the pieces need.
enum KeySignature {
  none([]),

  /// One sharp, on F: G major.
  oneSharp([NoteLetter.f]);

  const KeySignature(this.sharps);

  final List<NoteLetter> sharps;

  /// How [letter] sounds when no sign says otherwise.
  Accidental accidentalOf(NoteLetter letter) =>
      sharps.contains(letter) ? Accidental.sharp : Accidental.natural;
}

class MelodyNote {
  const MelodyNote(this.pitch, this.value);

  final Pitch pitch;
  final NoteValue value;
}

/// A note and when it sounds, from the start of the melody.
typedef TimedNote = ({Pitch pitch, Duration start, Duration length});

/// One melody line. It has no rests or ties yet,
/// because no piece needs them.
class Melody {
  const Melody({
    required this.id,
    required this.bars,
    required this.quarter,
    this.beatsPerBar = 4,
    this.beatUnit = 4,
    this.keySignature = KeySignature.none,
  });

  /// The top and bottom numbers of the time signature; the bottom one is 4
  /// or 8.
  final int beatsPerBar;
  final int beatUnit;
  final KeySignature keySignature;
  int get eighthsPerBar => beatsPerBar * 8 ~/ beatUnit;

  /// How many eighths are beamed together: a quarter's worth, or three in
  /// compound time such as 6/8, whose beat is a dotted quarter.
  int get eighthsPerBeam => beatUnit == 8 ? 3 : 2;

  /// Stable, language-neutral name.
  final String id;

  /// Each bar's notes; their values add up to [eighthsPerBar].
  final List<List<MelodyNote>> bars;

  /// How long a quarter note lasts when played.
  final Duration quarter;

  List<MelodyNote> get notes => [for (final bar in bars) ...bar];

  /// The sign written before each of [notes], or null for none. A note needs
  /// one when it differs from the key signature, or from an earlier note on
  /// the same line or space in its bar. A sign lasts until the bar ends.
  List<Accidental?> get writtenAccidentals {
    final signs = <Accidental?>[];
    for (final bar in bars) {
      // By diatonic index: each octave has its own sign.
      final inForce = <int, Accidental>{};
      for (final note in bar) {
        final pitch = note.pitch;
        final expected =
            inForce[pitch.diatonicIndex] ??
            keySignature.accidentalOf(pitch.letter);
        signs.add(pitch.accidental == expected ? null : pitch.accidental);
        inForce[pitch.diatonicIndex] = pitch.accidental;
      }
    }
    return signs;
  }

  /// Every note with its time at this melody's tempo, in order.
  List<TimedNote> get timeline {
    final eighth = quarter ~/ 2;
    var start = Duration.zero;
    final timed = <TimedNote>[];
    for (final note in notes) {
      final length = eighth * note.value.eighths;
      timed.add((pitch: note.pitch, start: start, length: length));
      start += length;
    }
    return timed;
  }
}
