import 'dart:math';

import 'package:final_proyect/core/audio/audio_engine.dart';
import 'package:final_proyect/core/music/pitch.dart';

/// Which recording plays each pitch. There is one every three semitones from
/// C2 to C6, so no note is shifted by more than one semitone. Sources and
/// license: assets/audio/piano/CREDITS.md.
abstract final class PianoSamples {
  /// C2 and C6, as MIDI numbers.
  static const lowestMidi = 36;
  static const highestMidi = 84;
  static const _spacing = 3;

  static String _asset(int midi) =>
      'assets/audio/piano/${Pitch.fromMidi(midi).code}.wav';

  static final List<String> assets = List.unmodifiable([
    for (var midi = lowestMidi; midi <= highestMidi; midi += _spacing)
      _asset(midi),
  ]);

  static bool covers(Pitch pitch) =>
      pitch.midi >= lowestMidi && pitch.midi <= highestMidi;

  /// [pitch] must satisfy [covers].
  static SampleVoice voiceFor(Pitch pitch) {
    assert(covers(pitch), 'No sample for ${pitch.code}');
    final recorded =
        lowestMidi + (pitch.midi - lowestMidi + 1) ~/ _spacing * _spacing;
    return SampleVoice(
      _asset(recorded),
      speed: pow(2, (pitch.midi - recorded) / 12).toDouble(),
    );
  }
}
