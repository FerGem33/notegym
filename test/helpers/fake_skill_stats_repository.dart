import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/skill_stats_repository.dart';

class FakeSkillStatsRepository implements SkillStatsRepository {
  List<SkillStat> stats = const [];
  DataFailure? failure;
  int reads = 0;

  @override
  Future<List<SkillStat>> fetchAll(String uid) async {
    reads++;
    if (failure case final failure?) throw DataException(failure);
    return stats;
  }
}
