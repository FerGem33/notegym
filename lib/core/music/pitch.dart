/// Language-neutral pitches. Note names are applied only when displayed.
library;

enum NoteLetter {
  c(0),
  d(2),
  e(4),
  f(5),
  g(7),
  a(9),
  b(11);

  const NoteLetter(this.semitone);

  /// Semitones above C.
  final int semitone;

  /// Whether a black key sits right above this letter's white key.
  bool get hasSharpKey => this != e && this != b;
}

enum Accidental {
  flat(-1, 'b'),
  natural(0, ''),
  sharp(1, 's');

  const Accidental(this.alteration, this.code);

  final int alteration;

  /// As used in [Pitch.code].
  final String code;
}

/// A written note in scientific pitch notation: middle C is C4.
///
/// C♯4 and D♭4 are different pitches that sound the same: compare [midi] to
/// ask whether they use the same piano key.
class Pitch {
  const Pitch(this.letter, this.octave, [this.accidental = Accidental.natural]);

  /// The natural note [index] letters above C0.
  factory Pitch.fromDiatonicIndex(int index) =>
      Pitch(NoteLetter.values[index % 7], index ~/ 7);

  /// The usual spelling for a MIDI number; black keys are sharps unless
  /// [preferFlats].
  factory Pitch.fromMidi(int midi, {bool preferFlats = false}) {
    final semitone = midi % 12;
    final octave = midi ~/ 12 - 1;
    for (final letter in NoteLetter.values) {
      if (letter.semitone == semitone) return Pitch(letter, octave);
    }
    final accidental = preferFlats ? Accidental.flat : Accidental.sharp;
    final letter = NoteLetter.values.firstWhere(
      (letter) => letter.semitone == semitone - accidental.alteration,
    );
    return Pitch(letter, octave, accidental);
  }

  /// Reads a [code] such as `A4`, `Fs4` or `Bb2`.
  factory Pitch.parse(String code) {
    final match = RegExp(r'^([A-G])([sb]?)(\d)$').firstMatch(code);
    if (match == null) throw FormatException('Not a pitch: $code');
    return Pitch(
      NoteLetter.values.byName(match[1]!.toLowerCase()),
      int.parse(match[3]!),
      Accidental.values.firstWhere((value) => value.code == match[2]),
    );
  }

  final NoteLetter letter;
  final int octave;
  final Accidental accidental;

  /// MIDI note number: C4 is 60, A4 is 69.
  int get midi => (octave + 1) * 12 + letter.semitone + accidental.alteration;

  /// Counts letters from C0; neighbors on the staff differ by one.
  int get diatonicIndex => octave * 7 + letter.index;

  /// Stable text form, also used in skill IDs.
  String get code => '${letter.name.toUpperCase()}${accidental.code}$octave';

  @override
  bool operator ==(Object other) =>
      other is Pitch &&
      other.letter == letter &&
      other.octave == octave &&
      other.accidental == accidental;

  @override
  int get hashCode => Object.hash(letter, octave, accidental);

  @override
  String toString() => code;
}
