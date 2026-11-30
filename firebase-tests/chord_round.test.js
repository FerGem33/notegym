// The heaviest write of a chord round: all four qualities, each with every
// confusion count, which the rules check one by one.
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  doc, getDoc, increment, serverTimestamp, writeBatch,
} from 'firebase/firestore';
import { ALICE, createEnvironment, createProfileBatch, dbFor } from './helpers.js';

const QUALITIES = ['maj', 'min', 'dim', 'aug'];

let env;
let db;
before(async () => (env = await createEnvironment()));
beforeEach(async () => {
  await env.clearFirestore();
  db = dbFor(env, ALICE);
  await createProfileBatch(db).commit();
});
after(() => env.cleanup());

/** Ten answers across the four qualities, with the given confusion counts. */
function chordRound({ confusions = QUALITIES } = {}) {
  const batch = writeBatch(db);
  batch.update(doc(db, 'users', ALICE), {
    totalXp: increment(20), streakCount: 1,
    lastPracticeDate: '2026-11-29', dailyDate: '2026-11-29',
    dailyXp: increment(20), 'unitProgress.chords': 1,
  });
  batch.update(doc(db, 'publicProfiles', ALICE), {
    weekId: '2026-W48', weeklyXp: increment(20),
  });
  for (const id of QUALITIES) {
    batch.set(doc(db, 'users', ALICE, 'skillStats', `chord_${id}`), {
      attempts: increment(3), correct: increment(0),
      confusions: Object.fromEntries(confusions.map((other) => [other, increment(1)])),
      updatedAt: serverTimestamp(),
    }, { merge: true });
  }
  return batch;
}

const stat = async (id) =>
  (await getDoc(doc(db, 'users', ALICE, 'skillStats', `chord_${id}`))).data();

describe('saving a chord round', () => {
  test('the heaviest round is accepted when new and when updating', async () => {
    await assertSucceeds(chordRound().commit());
    await assertSucceeds(chordRound().commit());

    const dim = await stat('dim');
    assert.equal(dim.attempts, 6);
    assert.equal(Object.keys(dim.confusions).length, 4);
    assert.equal(dim.confusions.aug, 2);
  });

  test('a round without mistakes keeps earlier confusions', async () => {
    await chordRound({ confusions: ['aug'] }).commit();
    const batch = writeBatch(db);
    batch.set(doc(db, 'users', ALICE, 'skillStats', 'chord_maj'), {
      attempts: increment(1), correct: increment(1),
      updatedAt: serverTimestamp(),
    }, { merge: true });
    await assertSucceeds(batch.commit());

    assert.deepEqual((await stat('maj')).confusions, { aug: 1 });
  });

  test('an interval cannot be counted as a chord confusion', async () => {
    await assertFails(chordRound({ confusions: ['M3'] }).commit());
  });
});
