import 'dart:math';

import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Replaceable with a seeded generator in tests.
final intervalRandomProvider = Provider<Random>((ref) => Random());

/// Passing rounds of the intervals unit, which set the level. Null while the
/// profile loads. Without a profile it is 0, so practice is still possible.
final intervalRoundsProvider = Provider.autoDispose<int?>((ref) {
  final user = ref.watch(userProgressProvider);
  final stored = user.value?.unitProgress[UnitId.intervals];
  // A round just finished may not have reached the live stream yet.
  final last = ref.watch(lastRoundProvider);
  final fresh = last?.round.unit == UnitId.intervals ? last?.unitRounds : null;
  if (!user.hasValue && !user.hasError && fresh == null) return null;
  // Progress only grows, so the larger value is the current one.
  return max(stored ?? 0, fresh ?? 0);
});
