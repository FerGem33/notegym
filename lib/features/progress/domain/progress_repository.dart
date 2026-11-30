import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/progress_update.dart';

/// A round stored on the phone and waiting to reach the server.
class QueuedSave {
  const QueuedSave({required this.update, required this.confirmed});

  final ProgressUpdate update;

  /// Completes when the server accepts it, which offline may be much later
  /// (or after the app restarts). Fails with a `DataException` if the server
  /// rejects it; nothing is changed then.
  final Future<void> confirmed;
}

abstract interface class ProgressRepository {
  /// Queues everything a finished round changes, as one atomic write. Returns
  /// without waiting for the server. Throws a `DataException` if the current
  /// profile can't be read, in which case nothing was queued.
  Future<QueuedSave> saveRound({
    required String uid,
    required CompletedRound round,
    required DateTime now,
  });
}
