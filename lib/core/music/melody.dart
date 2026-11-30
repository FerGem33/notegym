/// Written melodies: pitches with their rhythm. Pure Dart.
library;

import 'package:final_proyect/core/music/pitch.dart';

/// How long a note lasts, counted in eighth notes.
enum NoteValue {
  eighth(1),
  quarter(2),
  dottedQuarter(3),
  half(4);

  const NoteValue(this.eighths);

  final int eighths;

  bool get isDotted => this == dottedQuarter;
  bool get hasOpenHead => this == half;
}

class MelodyNote {
  const MelodyNote(this.pitch, this.value);

  final Pitch pitch;
  final NoteValue value;
}

/// A note and when it sounds, from the start of the melody.
typedef TimedNote = ({Pitch pitch, Duration start, Duration length});

/// One melody line in 4/4. It has no rests, ties, key signature or
/// accidentals yet, because no piece needs them.
class Melody {
  const Melody({required this.id, required this.bars, required this.quarter});

  static const beatsPerBar = 4;
  static const eighthsPerBar = beatsPerBar * 2;

  /// Stable, language-neutral name.
  final String id;

  /// Each bar's notes; their values add up to [eighthsPerBar].
  final List<List<MelodyNote>> bars;

  /// How long a quarter note lasts when played.
  final Duration quarter;

  List<MelodyNote> get notes => [for (final bar in bars) ...bar];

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
