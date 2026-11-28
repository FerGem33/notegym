import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';

SkillStat skillStatFromMap(String skillId, Map<String, dynamic> data) {
  final attempts = data['attempts'];
  final correct = data['correct'];
  // Only interval and chord skills have it.
  final confusions = data['confusions'] ?? const <String, int>{};
  final updatedAt = data['updatedAt'];
  if (!SkillIds.isValid(skillId) ||
      attempts is! int ||
      correct is! int ||
      confusions is! Map ||
      confusions.values.any((times) => times is! int)) {
    throw const FormatException('Invalid skill stat');
  }
  return SkillStat(
    skillId: skillId,
    attempts: attempts,
    correct: correct,
    confusions: Map<String, int>.from(confusions),
    updatedAt: updatedAt is Timestamp ? updatedAt.toDate() : null,
  );
}
