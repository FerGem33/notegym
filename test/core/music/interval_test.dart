import 'package:final_proyect/core/music/interval.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('semitones, from music theory', () {
    expect(
      {for (final i in MusicInterval.values) i.id: i.semitones},
      {
        'm2': 1, 'M2': 2, 'm3': 3, 'M3': 4, 'P4': 5, 'TT': 6, //
        'P5': 7, 'm6': 8, 'M6': 9, 'm7': 10, 'M7': 11, 'P8': 12,
      },
    );
  });

  test('the upper note, from middle C', () {
    final c4 = Pitch.parse('C4');
    for (final (interval, upper) in [
      (MusicInterval.minorSecond, 'Cs4'),
      (MusicInterval.majorSecond, 'D4'),
      (MusicInterval.minorThird, 'Ds4'),
      (MusicInterval.majorThird, 'E4'),
      (MusicInterval.perfectFourth, 'F4'),
      (MusicInterval.tritone, 'Fs4'),
      (MusicInterval.perfectFifth, 'G4'),
      (MusicInterval.minorSixth, 'Gs4'),
      (MusicInterval.majorSixth, 'A4'),
      (MusicInterval.minorSeventh, 'As4'),
      (MusicInterval.majorSeventh, 'B4'),
      (MusicInterval.octave, 'C5'),
    ]) {
      expect(interval.above(c4).midi, Pitch.parse(upper).midi);
    }
  });

  test('crosses octaves from any note', () {
    expect(MusicInterval.minorSecond.above(Pitch.parse('B3')).code, 'C4');
    expect(MusicInterval.perfectFifth.above(Pitch.parse('Fs4')).code, 'Cs5');
  });

  test('IDs are exactly the ones skill stats and rules use', () {
    expect(MusicInterval.values.map((i) => i.id), SkillIds.intervals);
    for (final interval in MusicInterval.values) {
      expect(SkillIds.isValid(SkillIds.interval(interval.id)), isTrue);
    }
  });
}
