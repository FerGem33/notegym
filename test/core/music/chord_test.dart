import 'package:final_proyect/core/music/chord.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each quality on middle C, from music theory', () {
    final c4 = Pitch.parse('C4');
    for (final (quality, notes) in [
      (ChordQuality.major, ['C4', 'E4', 'G4']),
      (ChordQuality.minor, ['C4', 'Eb4', 'G4']),
      (ChordQuality.diminished, ['C4', 'Eb4', 'Gb4']),
      (ChordQuality.augmented, ['C4', 'E4', 'Gs4']),
    ]) {
      // By key: the spelling doesn't change the sound.
      expect(
        quality.on(c4).map((note) => note.midi),
        notes.map((code) => Pitch.parse(code).midi),
        reason: quality.id,
      );
    }
  });

  test('crosses octaves from any root', () {
    expect(ChordQuality.major.on(Pitch.parse('A3')).map((p) => p.code), [
      'A3',
      'Cs4',
      'E4',
    ]);
    expect(ChordQuality.minor.on(Pitch.parse('B4')).map((p) => p.code), [
      'B4',
      'D5',
      'Fs5',
    ]);
  });

  test('IDs are exactly the ones skill stats and rules use', () {
    expect(ChordQuality.values.map((q) => q.id), SkillIds.chords);
    for (final quality in ChordQuality.values) {
      expect(SkillIds.isValid(SkillIds.chord(quality.id)), isTrue);
    }
  });
}
