import 'dart:async';

import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How long until stored progress can mean something else: the next local
/// midnight (streak, daily XP, challenge) or UTC midnight (weekly XP).
Duration untilNextDay(DateTime now) {
  final local = DateTime(now.year, now.month, now.day + 1).difference(now);
  final utc = now.toUtc();
  final world = DateTime.utc(utc.year, utc.month, utc.day + 1).difference(utc);
  return local < world ? local : world;
}

/// The time to read stored progress at. It's refreshed when the day changes
/// while the app is open, and when the app comes back to the foreground,
/// because a timer doesn't run reliably in the background.
final nowProvider = Provider.autoDispose<DateTime>((ref) {
  final now = ref.watch(clockProvider)();
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  // A second late, so the new day has surely started.
  final timer = Timer(
    untilNextDay(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
  return now;
});
