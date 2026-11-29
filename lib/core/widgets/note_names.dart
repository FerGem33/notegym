import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/l10n/app_localizations.dart';

/// Localized note names: letters in English, solfège in Spanish.
extension NoteNames on AppLocalizations {
  String letterName(NoteLetter letter) => switch (letter) {
    NoteLetter.c => noteC,
    NoteLetter.d => noteD,
    NoteLetter.e => noteE,
    NoteLetter.f => noteF,
    NoteLetter.g => noteG,
    NoteLetter.a => noteA,
    NoteLetter.b => noteB,
  };

  /// Without the octave, such as "F sharp".
  String pitchName(Pitch pitch) {
    final name = letterName(pitch.letter);
    return switch (pitch.accidental) {
      Accidental.natural => name,
      Accidental.sharp => noteSharp(name),
      Accidental.flat => noteFlat(name),
    };
  }

  /// With the octave, such as "F sharp 4".
  String pitchNameWithOctave(Pitch pitch) =>
      noteWithOctave(pitchName(pitch), pitch.octave);

  /// What a screen reader says for a piano key. Black keys have two names.
  String pianoKeyName(int midi) {
    final sharp = Pitch.fromMidi(midi);
    if (sharp.accidental == Accidental.natural) {
      return pitchNameWithOctave(sharp);
    }
    return noteEitherName(
      pitchNameWithOctave(sharp),
      pitchNameWithOctave(Pitch.fromMidi(midi, preferFlats: true)),
    );
  }
}
