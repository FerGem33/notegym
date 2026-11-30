import 'dart:math';

import 'package:final_proyect/features/progress/domain/lesson_path.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens every unit while on, for testing. Only debug builds read it; it isn't
/// stored, so it's off again after a restart.
final debugUnlockAllProvider = NotifierProvider<DebugUnlockAll, bool>(
  DebugUnlockAll.new,
);

class DebugUnlockAll extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

/// The live lesson path. Null while the profile loads. Without a profile, or
/// if it can't be read, only the first unit is open.
final lessonPathProvider = Provider.autoDispose<LessonPath?>((ref) {
  final user = ref.watch(userProgressProvider);
  final last = ref.watch(lastRoundProvider);
  final unlockAll = kDebugMode && ref.watch(debugUnlockAllProvider);
  if (!user.hasValue && !user.hasError) return null;

  final progress = {...?user.value?.unitProgress};
  // A round just finished may not have reached the live stream yet. A save
  // that failed unlocks nothing.
  if (last != null && last.status != SaveStatus.failed) {
    if ((last.round.unit, last.unitRounds) case (final unit?, final rounds?)) {
      progress[unit] = max(progress[unit] ?? 0, rounds);
    }
  }
  return LessonPath(progress, unlockAll: unlockAll);
});
