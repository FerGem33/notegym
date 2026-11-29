import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('MIDI numbers', () {
    expect(Pitch.parse('C4').midi, 60);
    expect(Pitch.parse('A4').midi, 69);
    expect(Pitch.parse('C2').midi, 36);
    expect(Pitch.parse('C6').midi, 84);
    expect(Pitch.parse('Fs4').midi, 66);
    expect(Pitch.parse('Bb2').midi, 46);
    // The written octave follows the letter.
    expect(Pitch.parse('Cb4').midi, 59);
  });

  test('codes round-trip and reject nonsense', () {
    for (final code in ['A4', 'Fs4', 'Bb2', 'E2']) {
      expect(Pitch.parse(code).code, code);
    }
    for (final bad in ['H4', 'A', 'a4', 'A#4', 'Abb4', 'A44']) {
      expect(() => Pitch.parse(bad), throwsFormatException, reason: bad);
    }
  });

  test('C sharp and D flat share a key but are different pitches', () {
    final sharp = Pitch.parse('Cs4');
    final flat = Pitch.parse('Db4');
    expect(sharp.midi, flat.midi);
    expect(sharp, isNot(flat));
    expect(Pitch.fromMidi(61), sharp);
    expect(Pitch.fromMidi(61, preferFlats: true), flat);
  });

  test('every MIDI number in C2-C6 converts both ways', () {
    for (var midi = 36; midi <= 84; midi++) {
      expect(Pitch.fromMidi(midi).midi, midi);
      expect(Pitch.fromMidi(midi, preferFlats: true).midi, midi);
    }
  });

  test('codes work as reading skill IDs', () {
    for (var midi = 36; midi <= 84; midi++) {
      for (final flats in [false, true]) {
        final code = Pitch.fromMidi(midi, preferFlats: flats).code;
        // The ID format covers octaves 2 to 5.
        if (midi < 84) {
          expect(SkillIds.isValid('read_treble_$code'), isTrue, reason: code);
        }
      }
    }
  });
}
