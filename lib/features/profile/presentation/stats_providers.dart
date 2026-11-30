import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/progress/data/firestore_skill_stats_repository.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/skill_stats_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final skillStatsRepositoryProvider = Provider<SkillStatsRepository>(
  (ref) => FirestoreSkillStatsRepository(FirebaseFirestore.instance),
);

/// Read each time Profile is opened; see `StatsSection`.
final skillStatsProvider = FutureProvider.autoDispose<List<SkillStat>>((
  ref,
) async {
  final uid = ref.watch(sessionProvider.select((session) => session.value?.id));
  if (uid == null) return const [];
  return ref.watch(skillStatsRepositoryProvider).fetchAll(uid);
}, retry: (retryCount, error) => null);
