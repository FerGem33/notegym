import 'package:final_proyect/core/music/clef.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';

/// One note to name.
class ReadingQuestion {
  const ReadingQuestion(this.clef, this.pitch);

  final Clef clef;
  final Pitch pitch;

  String get skillId => 'read_${clef.name}_${pitch.code}';

  /// The piano key that answers it, 0 for C to 11 for B. Any octave counts.
  int get keyClass => pitch.midi % 12;

  bool isAnsweredBy(Pitch key) => key.midi % 12 == keyClass;

  /// How a pressed [key] sounds: in the octave of the written note, whatever
  /// octave the piano shows.
  Pitch soundFor(Pitch key) =>
      Pitch.fromMidi((pitch.octave + 1) * 12 + key.midi % 12);

  @override
  bool operator ==(Object other) =>
      other is ReadingQuestion && other.clef == clef && other.pitch == pitch;

  @override
  int get hashCode => Object.hash(clef, pitch);

  @override
  String toString() => skillId;
}

/// What a note reading round practices.
enum ReadingContent {
  treble(UnitId.treble),
  bass(UnitId.bass),
  accidentals(UnitId.accidentals);

  const ReadingContent(this.unit);

  final UnitId unit;

  /// Every question this content can ask.
  List<ReadingQuestion> get questions => switch (this) {
    treble => _naturals(Clef.treble),
    bass => _naturals(Clef.bass),
    accidentals => [..._altered(Clef.treble), ..._altered(Clef.bass)],
  };

  static List<ReadingQuestion> _naturals(Clef clef) => [
    for (final pitch in clef.readingNotes) ReadingQuestion(clef, pitch),
  ];

  /// Sharps and flats that fall on black keys, on the reading range's staff
  /// positions. E♯, B♯, C♭ and F♭ aren't asked.
  static List<ReadingQuestion> _altered(Clef clef) => [
    for (final natural in clef.readingNotes)
      for (final accidental in [Accidental.sharp, Accidental.flat])
        if (_isBlackKey(natural, accidental))
          ReadingQuestion(
            clef,
            Pitch(natural.letter, natural.octave, accidental),
          ),
  ];

  static bool _isBlackKey(Pitch natural, Accidental accidental) {
    final semitone = (natural.letter.semitone + accidental.alteration) % 12;
    return NoteLetter.values.every((letter) => letter.semitone != semitone);
  }
}
