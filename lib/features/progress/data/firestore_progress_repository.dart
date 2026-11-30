import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_proyect/core/data/firestore_errors.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/profile/data/profile_mappers.dart';
import 'package:final_proyect/features/progress/data/round_writes.dart';
import 'package:final_proyect/features/progress/domain/completed_round.dart';
import 'package:final_proyect/features/progress/domain/progress_repository.dart';
import 'package:final_proyect/features/progress/domain/progress_update.dart';

class _FirestoreValues implements ServerValues {
  const _FirestoreValues();

  @override
  Object increment(int amount) => FieldValue.increment(amount);

  @override
  Object serverTimestamp() => FieldValue.serverTimestamp();
}

class FirestoreProgressRepository implements ProgressRepository {
  FirestoreProgressRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<QueuedSave> saveRound({
    required String uid,
    required CompletedRound round,
    required DateTime now,
  }) => guardData(() async {
    final user = await _latest('users/$uid');
    final publicProfile = await _latest('publicProfiles/$uid');
    final update = planProgress(
      user: userProfileFromMap(user),
      publicProfile: publicProfileFromMap(publicProfile),
      round: round,
      now: now,
    );

    // A batch, unlike a transaction, can be queued while offline.
    final batch = _firestore.batch();
    for (final write in roundWrites(uid, update, const _FirestoreValues())) {
      final document = _firestore.doc(write.path);
      if (write.merge) {
        batch.set(document, write.data, SetOptions(merge: true));
      } else {
        batch.update(document, write.data);
      }
    }
    // Not awaited: this only completes once the server answers.
    final confirmed = batch.commit().catchError(
      (Object error) => throw toDataException(error),
    );
    return QueuedSave(update: update, confirmed: confirmed);
  });

  /// The phone's copy, which includes rounds not yet synced. The profile
  /// screens keep it current; the server is only asked if there is none.
  Future<Map<String, dynamic>> _latest(String path) async {
    final document = _firestore.doc(path);
    Map<String, dynamic>? data;
    try {
      data = (await document.get(const GetOptions(source: Source.cache)))
          .data();
    } on FirebaseException {
      // Not cached.
    }
    data ??= (await document.get()).data();
    if (data == null) throw const DataException(DataFailure.invalidData);
    return data;
  }
}
