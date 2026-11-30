import 'package:final_proyect/features/profile/domain/practice_stats.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:flutter_test/flutter_test.dart';

SkillStat _stat(
  String id,
  int correct,
  int attempts, [
  Map<String, int> confusions = const {},
]) => SkillStat(
  skillId: id,
  attempts: attempts,
  correct: correct,
  confusions: confusions,
);

List<String> _weak(List<SkillStat> stats) =>
    findWeakSpots(stats).map((spot) => spot.stat.skillId).toList();

void main() {
  test('totals are added per exercise', () {
    final stats = PracticeStats.from([
      _stat('read_treble_C4', 3, 4),
      _stat('read_bass_E2', 2, 2),
      _stat('interval_M3', 1, 3),
    ]);
    final reading = stats.totals[SkillKind.reading]!;
    expect((reading.correct, reading.attempts), (5, 6));
    // Rounded down.
    expect(reading.accuracyPercent, 83);
    expect(stats.totals[SkillKind.intervals]!.accuracyPercent, 33);
    expect(stats.totals[SkillKind.chords]!.attempts, 0);
    expect(stats.totals[SkillKind.chords]!.accuracyPercent, 0);
    expect(stats.hasAnswers, isTrue);
    expect(PracticeStats.from(const []).hasAnswers, isFalse);
  });

  test('weak spots need 3 answers and less than 80%', () {
    expect(
      _weak([
        _stat('read_treble_C4', 0, 2),
        _stat('read_treble_D4', 4, 5),
        _stat('read_treble_E4', 2, 3),
        _stat('read_treble_F4', 79, 100),
      ]),
      ['read_treble_E4', 'read_treble_F4'],
    );
  });

  test('lowest accuracy first, then most answers; at most 5', () {
    expect(
      _weak([
        _stat('read_treble_C4', 2, 4),
        _stat('read_treble_D4', 1, 10),
        _stat('read_treble_E4', 5, 10),
        _stat('read_treble_F4', 0, 3),
        _stat('read_treble_G4', 3, 5),
        _stat('read_treble_A4', 7, 10),
        _stat('read_treble_B4', 3, 4),
      ]),
      [
        'read_treble_F4',
        'read_treble_D4',
        'read_treble_E4',
        'read_treble_C4',
        'read_treble_G4',
      ],
    );
  });

  test('names the most chosen wrong answer', () {
    final spots = findWeakSpots([
      _stat('interval_M3', 0, 5, {'m3': 1, 'P4': 3}),
      // A tie goes to the answer listed first.
      _stat('chord_dim', 0, 4, {'aug': 2, 'min': 2}),
      _stat('read_treble_C4', 0, 3),
    ]);
    expect(
      {for (final spot in spots) spot.stat.skillId: spot.confusedWith},
      {'interval_M3': 'P4', 'chord_dim': 'min', 'read_treble_C4': null},
    );
  });

  test('too few answers cannot be judged', () {
    expect(PracticeStats.canJudge([_stat('chord_maj', 0, 2)]), isFalse);
    expect(PracticeStats.canJudge([_stat('chord_maj', 3, 3)]), isTrue);
  });
}
