import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/data/firestore_errors.dart';
import 'package:final_proyect/features/progress/data/skill_stat_mapper.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/skill_stats_repository.dart';

class FirestoreSkillStatsRepository implements SkillStatsRepository {
  FirestoreSkillStatsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<SkillStat>> fetchAll(String uid) => guardData(() async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('skillStats')
        .get();
    return [
      for (final doc in snapshot.docs) skillStatFromMap(doc.id, doc.data()),
    ];
  });
}
