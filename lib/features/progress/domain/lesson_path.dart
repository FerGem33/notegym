import 'package:final_proyect/features/progress/domain/unit_id.dart';

enum LessonStatus {
  completed,

  /// The first unit still to complete: where to continue.
  current,

  /// Unlocked and incomplete, but not the one to continue with.
  open,
  locked,
}

/// Which units of the lesson path can be played, from the passing rounds of
/// each one.
class LessonPath {
  const LessonPath(this.progress, {this.unlockAll = false});

  /// Passing rounds per unit. Missing units have none.
  final Map<UnitId, int> progress;

  /// Opens every unit, for testing. Progress is unchanged.
  final bool unlockAll;

  int rounds(UnitId unit) => progress[unit] ?? 0;

  bool isCompleted(UnitId unit) => rounds(unit) >= UnitId.roundsToComplete;

  /// The unit that must be completed first; null for the first one.
  static UnitId? requiredFor(UnitId unit) =>
      unit.index == 0 ? null : UnitId.values[unit.index - 1];

  bool isUnlocked(UnitId unit) {
    final required = requiredFor(unit);
    return unlockAll ||
        required == null ||
        isCompleted(required) ||
        // Progress already earned is never locked away. Units had no locks
        // before the lesson path existed.
        rounds(unit) > 0;
  }

  UnitId? get _current {
    for (final unit in UnitId.values) {
      if (isUnlocked(unit) && !isCompleted(unit)) return unit;
    }
    return null;
  }

  LessonStatus status(UnitId unit) {
    if (!isUnlocked(unit)) return LessonStatus.locked;
    if (isCompleted(unit)) return LessonStatus.completed;
    return unit == _current ? LessonStatus.current : LessonStatus.open;
  }
}
