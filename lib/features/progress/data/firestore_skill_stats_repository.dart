import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/data/firestore_errors.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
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
    // Offline, an empty answer from the phone doesn't mean there are no stats.
    if (snapshot.docs.isEmpty && snapshot.metadata.isFromCache) {
      throw const DataException(DataFailure.network);
    }
    return [
      for (final doc in snapshot.docs) skillStatFromMap(doc.id, doc.data()),
    ];
  });
}
