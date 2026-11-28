import 'package:final_proyect/features/progress/domain/skill_stat.dart';

/// Methods throw a `DataException`. Phase 6 adds saving round results.
abstract interface class SkillStatsRepository {
  Future<List<SkillStat>> fetchAll(String uid);
}
