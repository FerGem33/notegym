import 'dart:math';

import 'package:final_proyect/core/music/interval.dart';

/// The intervals being practiced. The set grows as rounds are passed.
enum IntervalLevel {
  /// Easy to tell apart.
  first({
    MusicInterval.majorSecond,
    MusicInterval.majorThird,
    MusicInterval.perfectFifth,
    MusicInterval.octave,
  }),
  second({
    MusicInterval.minorSecond,
    MusicInterval.majorSecond,
    MusicInterval.minorThird,
    MusicInterval.majorThird,
    MusicInterval.perfectFourth,
    MusicInterval.perfectFifth,
    MusicInterval.octave,
  }),
  third({...MusicInterval.values});

  const IntervalLevel(this._set);

  final Set<MusicInterval> _set;

  /// Smallest first, the order of the answer buttons.
  List<MusicInterval> get intervals => [
    for (final interval in MusicInterval.values)
      if (_set.contains(interval)) interval,
  ];

  /// 1, 2 or 3.
  int get number => index + 1;

  /// Each passing round of the intervals unit moves up a level.
  static IntervalLevel forPassingRounds(int rounds) =>
      values[max(0, min(rounds, values.length - 1))];
}
