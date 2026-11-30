import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/scoring.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter_test/flutter_test.dart';

CompletedRound roundOf(int correct, int wrong) => CompletedRound(
  unit: UnitId.treble,
  answers: [
    for (var i = 0; i < correct; i++)
      const SkillAnswer('read_treble_C4', correct: true),
    for (var i = 0; i < wrong; i++)
      const SkillAnswer('read_treble_D4', correct: false),
  ],
);

void main() {
  test('2 XP per correct answer', () {
    expect(roundOf(0, 0).xp, 0);
    expect(roundOf(3, 4).xp, 6);
  });

  test('the bonus needs 80% and at least 10 answers', () {
    // Perfect, but only 9 answers.
    expect(roundOf(9, 0).bonus, 0);
    expect(roundOf(10, 0).xp, 30);
    // Exactly 80%.
    expect(roundOf(8, 2).bonus, 10);
    expect(roundOf(12, 3).bonus, 10);
    // 79.x% must not round up.
    expect(roundOf(79, 21).passes, isFalse);
    expect(roundOf(79, 21).accuracyPercent, 79);
    expect(roundOf(11, 3).accuracyPercent, 78);
    expect(roundOf(11, 3).passes, isFalse);
  });

  test('one round never earns more than the rules accept', () {
    expect(Scoring.maxXpPerRound, 200);
    expect(roundOf(95, 0).xp, 200);
    expect(roundOf(150, 0).xp, 200);
    expect(roundOf(94, 0).xp, 198);
  });

  test('only a round with answers counts as practice', () {
    expect(roundOf(0, 0).countsAsPractice, isFalse);
    expect(roundOf(0, 0).accuracyPercent, 0);
    expect(roundOf(0, 1).countsAsPractice, isTrue);
  });

  test('answers are totalled by skill, with confusions', () {
    final tallies = tallyBySkill(const [
      SkillAnswer('interval_m3', correct: true),
      SkillAnswer('interval_m3', correct: false, confusedWith: 'M3'),
      SkillAnswer('interval_m3', correct: false, confusedWith: 'M3'),
      SkillAnswer('read_bass_C3', correct: false),
    ]);

    final third = tallies['interval_m3']!;
    expect((third.attempts, third.correct), (3, 1));
    expect(third.confusions, {'M3': 2});
    expect(tallies['read_bass_C3']!.confusions, isEmpty);
  });
}
