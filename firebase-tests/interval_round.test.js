// The heaviest write of an interval round: ten different intervals, each with
// every confusion count, which the rules check one by one.
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  doc, getDoc, increment, serverTimestamp, writeBatch,
} from 'firebase/firestore';
import { ALICE, createEnvironment, createProfileBatch, dbFor } from './helpers.js';

const INTERVALS = [
  'm2', 'M2', 'm3', 'M3', 'P4', 'TT', 'P5', 'm6', 'M6', 'm7', 'M7', 'P8',
];

let env;
let db;
before(async () => (env = await createEnvironment()));
beforeEach(async () => {
  await env.clearFirestore();
  db = dbFor(env, ALICE);
  await createProfileBatch(db).commit();
});
after(() => env.cleanup());

/** Ten answers about ten intervals, each confused with every other one. */
function worstRound({ confusions = INTERVALS } = {}) {
  const batch = writeBatch(db);
  batch.update(doc(db, 'users', ALICE), {
    totalXp: increment(20), streakCount: 1,
    lastPracticeDate: '2026-11-29', dailyDate: '2026-11-29',
    dailyXp: increment(20), 'unitProgress.intervals': 1,
  });
  batch.update(doc(db, 'publicProfiles', ALICE), {
    weekId: '2026-W48', weeklyXp: increment(20),
  });
  for (const id of INTERVALS.slice(0, 10)) {
    batch.set(doc(db, 'users', ALICE, 'skillStats', `interval_${id}`), {
      attempts: increment(12), correct: increment(0),
      confusions: Object.fromEntries(confusions.map((other) => [other, increment(1)])),
      updatedAt: serverTimestamp(),
    }, { merge: true });
  }
  return batch;
}

describe('saving an interval round', () => {
  test('the heaviest round is accepted when new and when updating', async () => {
    await assertSucceeds(worstRound().commit());
    await assertSucceeds(worstRound().commit());

    const stat = (await getDoc(
      doc(db, 'users', ALICE, 'skillStats', 'interval_m3'))).data();
    assert.equal(stat.attempts, 24);
    assert.equal(Object.keys(stat.confusions).length, 12);
    assert.equal(stat.confusions.M3, 2);
  });

  test('a round without mistakes keeps earlier confusions', async () => {
    await worstRound({ confusions: ['TT'] }).commit();
    const batch = writeBatch(db);
    batch.set(doc(db, 'users', ALICE, 'skillStats', 'interval_m2'), {
      attempts: increment(1), correct: increment(1),
      updatedAt: serverTimestamp(),
    }, { merge: true });
    await assertSucceeds(batch.commit());

    const stat = (await getDoc(
      doc(db, 'users', ALICE, 'skillStats', 'interval_m2'))).data();
    assert.deepEqual(stat.confusions, { TT: 1 });
  });

  test('a chord cannot be counted as an interval confusion', async () => {
    await assertFails(worstRound({ confusions: ['maj'] }).commit());
  });
});
