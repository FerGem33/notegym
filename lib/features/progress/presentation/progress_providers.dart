import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:final_proyect/features/progress/data/firestore_progress_repository.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/progress_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current local time, replaceable in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => FirestoreProgressRepository(FirebaseFirestore.instance),
);

final _uidProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((session) => session.value?.id)),
);

/// The signed-in user's progress, updating live (also from unsynced writes).
/// Watching both also keeps the phone's copy current for saving offline.
final userProgressProvider = StreamProvider.autoDispose<UserProfile?>((ref) {
  final uid = ref.watch(_uidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(profileRepositoryProvider).watchUser(uid);
});

final publicProgressProvider = StreamProvider.autoDispose<PublicProfile?>((
  ref,
) {
  final uid = ref.watch(_uidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(profileRepositoryProvider).watchPublicProfile(uid);
});

enum SaveStatus {
  /// A round with no answers.
  nothingToSave,
  saving,

  /// On the phone; the server hasn't answered yet.
  waitingForServer,

  /// The server accepted it.
  synced,

  /// Not saved. Can be retried.
  failed,
}

class LastRound {
  const LastRound({
    required this.round,
    required this.replayPath,
    required this.status,
    this.unitRounds,
    this.unitAdvanced = false,
    this.savedXp,
    this.challengeRewarded = false,
  });

  final CompletedRound round;

  /// The route that plays the same exercise again.
  final String replayPath;
  final SaveStatus status;

  /// Passing rounds of the unit after saving; null until known.
  final int? unitRounds;
  final bool unitAdvanced;

  /// The XP saved, including any daily challenge reward; null until known.
  final int? savedXp;
  final bool challengeRewarded;

  /// What the round earned, as far as it's known.
  int get xp => savedXp ?? round.xp;

  LastRound copyWith({
    SaveStatus? status,
    int? unitRounds,
    bool? unitAdvanced,
    int? savedXp,
    bool? challengeRewarded,
  }) => LastRound(
    round: round,
    replayPath: replayPath,
    status: status ?? this.status,
    unitRounds: unitRounds ?? this.unitRounds,
    unitAdvanced: unitAdvanced ?? this.unitAdvanced,
    savedXp: savedXp ?? this.savedXp,
    challengeRewarded: challengeRewarded ?? this.challengeRewarded,
  );
}

/// How long to wait for the server before saying the round will sync later.
const serverPatience = Duration(seconds: 3);

/// The latest finished round and how saving it went. Every exercise ends by
/// calling [LastRoundController.finish], and the results screen shows it.
final lastRoundProvider = NotifierProvider<LastRoundController, LastRound?>(
  LastRoundController.new,
);

class LastRoundController extends Notifier<LastRound?> {
  /// Ignores late answers about an earlier round.
  int _generation = 0;
  DateTime? _finishedAt;
  Timer? _patience;

  @override
  LastRound? build() {
    // Another account never sees these results.
    ref.watch(_uidProvider);
    _generation++;
    ref.onDispose(() => _patience?.cancel());
    return null;
  }

  Future<void> finish(CompletedRound round, {required String replayPath}) {
    _generation++;
    _finishedAt = ref.read(clockProvider)();
    state = LastRound(
      round: round,
      replayPath: replayPath,
      status: round.countsAsPractice
          ? SaveStatus.saving
          : SaveStatus.nothingToSave,
    );
    return round.countsAsPractice ? _save() : Future.value();
  }

  /// Safe after a failure: a failed or rejected save changed nothing.
  Future<void> retry() {
    if (state?.status != SaveStatus.failed) return Future.value();
    // Missing profile documents are a likely cause.
    ref.invalidate(profileSyncProvider);
    state = state!.copyWith(status: SaveStatus.saving);
    return _save();
  }

  Future<void> _save() async {
    final generation = _generation;
    final uid = ref.read(_uidProvider);
    bool isCurrent() => ref.mounted && generation == _generation;
    void setStatus(SaveStatus status) {
      if (isCurrent()) state = state!.copyWith(status: status);
    }

    if (uid == null) return setStatus(SaveStatus.failed);
    _patience?.cancel();
    _patience = Timer(serverPatience, () {
      if (isCurrent() && state!.status == SaveStatus.saving) {
        setStatus(SaveStatus.waitingForServer);
      }
    });

    final QueuedSave queued;
    try {
      queued = await ref
          .read(progressRepositoryProvider)
          // The time the round ended, even if saving is retried later.
          .saveRound(uid: uid, round: state!.round, now: _finishedAt!);
    } on Exception {
      _patience?.cancel();
      return setStatus(SaveStatus.failed);
    }
    if (!isCurrent()) return;
    state = state!.copyWith(
      unitRounds: queued.update.unitRounds,
      unitAdvanced: queued.update.unitAdvanced,
      savedXp: queued.update.xp,
      challengeRewarded: queued.update.rewardsChallenge,
    );

    // The results don't wait for this.
    unawaited(
      queued.confirmed.then(
        (_) {
          if (!isCurrent()) return;
          _patience?.cancel();
          setStatus(SaveStatus.synced);
        },
        onError: (Object _) {
          if (!isCurrent()) return;
          _patience?.cancel();
          setStatus(SaveStatus.failed);
        },
      ),
    );
  }
}
