import 'dart:async';

import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/progress_repository.dart';
import 'package:final_proyect/features/progress/domain/progress_update.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';

const emptyUser = UserProfile(displayName: 'Ana', language: 'en');

/// Every lesson unlocked.
const unlockedUser = UserProfile(
  displayName: 'Ana',
  language: 'en',
  unitProgress: {
    UnitId.treble: 3,
    UnitId.bass: 3,
    UnitId.accidentals: 3,
    UnitId.intervals: 3,
    UnitId.chords: 3,
  },
);
const emptyPublicProfile = PublicProfile(
  displayName: 'Ana',
  friendCode: 'ABCD2345',
  weekId: '2026-W48',
);

class FakeProgressRepository implements ProgressRepository {
  UserProfile user = emptyUser;

  /// Thrown before anything is queued while set.
  DataFailure? failure;

  /// One entry per queued save; complete it as the server would.
  final server = <Completer<void>>[];
  final rounds = <CompletedRound>[];
  final times = <DateTime>[];

  void accept() => server.last.complete();
  void reject() => server.last.completeError(
    const DataException(DataFailure.permissionDenied),
  );

  @override
  Future<QueuedSave> saveRound({
    required String uid,
    required CompletedRound round,
    required DateTime now,
  }) async {
    if (failure case final failure?) throw DataException(failure);
    rounds.add(round);
    times.add(now);
    final answer = Completer<void>();
    server.add(answer);
    return QueuedSave(
      update: planProgress(
        user: user,
        publicProfile: emptyPublicProfile,
        round: round,
        now: now,
      ),
      confirmed: answer.future,
    );
  }
}
