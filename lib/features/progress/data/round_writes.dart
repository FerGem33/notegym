import 'package:final_proyect/features/progress/domain/progress_update.dart';

/// Server-side values, replaceable in tests.
abstract interface class ServerValues {
  Object increment(int amount);
  Object serverTimestamp();
}

class DocumentWrite {
  const DocumentWrite.update(this.path, this.data) : merge = false;

  /// Creates the document if missing, otherwise changes only these fields.
  const DocumentWrite.merge(this.path, this.data) : merge = true;

  final String path;
  final Map<String, Object> data;
  final bool merge;
}

/// The documents a round changes. Increments, not totals, so rounds saved
/// offline add up. Keep in step with firestore.rules: a contract test and
/// firebase-tests share fixtures/round_save.json.
List<DocumentWrite> roundWrites(
  String uid,
  ProgressUpdate update,
  ServerValues values,
) {
  Object added(int amount, {required bool toExisting}) =>
      toExisting ? values.increment(amount) : amount;

  return [
    DocumentWrite.update('users/$uid', {
      'totalXp': values.increment(update.xp),
      'streakCount': update.streakCount,
      'lastPracticeDate': update.today,
      'dailyDate': update.today,
      'dailyXp': added(update.xp, toExisting: update.sameDay),
      // A set value, not an increment: it must never pass the rules' limit.
      if (update.unitAdvanced)
        'unitProgress.${update.unit!.name}': update.unitRounds!,
      'challengeDate': ?update.challengeDate,
    }),
    DocumentWrite.update('publicProfiles/$uid', {
      'weekId': update.week,
      'weeklyXp': added(update.xp, toExisting: update.sameWeek),
    }),
    for (final MapEntry(key: skillId, value: tally) in update.skills.entries)
      DocumentWrite.merge('users/$uid/skillStats/$skillId', {
        'attempts': values.increment(tally.attempts),
        'correct': values.increment(tally.correct),
        if (tally.confusions.isNotEmpty)
          'confusions': {
            for (final MapEntry(:key, :value) in tally.confusions.entries)
              key: values.increment(value),
          },
        'updatedAt': values.serverTimestamp(),
      }),
  ];
}
