import 'package:final_proyect/features/progress/data/skill_stat_mapper.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('skill IDs match the forms the rules accept', () {
    for (final id in [
      'read_treble_C4',
      'read_treble_Fs4',
      'read_bass_Bb2',
      for (final interval in SkillIds.intervals) SkillIds.interval(interval),
      for (final chord in SkillIds.chords) SkillIds.chord(chord),
    ]) {
      expect(SkillIds.isValid(id), isTrue, reason: id);
    }
    for (final id in [
      'read_alto_C4',
      'read_treble_H4',
      'read_treble_C9',
      'interval_maj',
      'interval_x_m3',
      'chord_m3',
      'chord_x_dim',
      'dim',
    ]) {
      expect(SkillIds.isValid(id), isFalse, reason: id);
    }
  });

  test('reads a stored skill, with or without confusions', () {
    final stat = skillStatFromMap('chord_dim', {
      'attempts': 4,
      'correct': 3,
      'confusions': {'min': 1},
      'updatedAt': null,
    });
    expect((stat.attempts, stat.correct), (4, 3));
    expect(stat.confusions, {'min': 1});
    expect(stat.updatedAt, isNull);

    final reading = skillStatFromMap('read_bass_C3', {
      'attempts': 1,
      'correct': 1,
    });
    expect(reading.confusions, isEmpty);
  });

  test('rejects a malformed skill', () {
    for (final data in <Map<String, dynamic>>[
      {'correct': 1},
      {'attempts': '1', 'correct': 1},
      {
        'attempts': 1,
        'correct': 1,
        'confusions': {'min': 'x'},
      },
    ]) {
      expect(() => skillStatFromMap('chord_dim', data), throwsFormatException);
    }
  });
}
