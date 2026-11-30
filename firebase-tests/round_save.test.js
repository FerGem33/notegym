// Saving a finished round, exactly as the app writes it, against the rules.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  doc, getDoc, increment, serverTimestamp, writeBatch,
} from 'firebase/firestore';
import {
  ALICE, BOB, createEnvironment, createProfileBatch, dbFor,
} from './helpers.js';

// The same file the Dart contract test compares the app's writes with.
const fixture = JSON.parse(
  readFileSync(new URL('./fixtures/round_save.json', import.meta.url), 'utf8'),
);

const revive = (value) => {
  if (value === '$serverTimestamp') return serverTimestamp();
  if (value && typeof value === 'object') {
    if ('$increment' in value) return increment(value.$increment);
    return Object.fromEntries(
      Object.entries(value).map(([key, inner]) => [key, revive(inner)]));
  }
  return value;
};

function batchOf(db, writes) {
  const batch = writeBatch(db);
  for (const { path, merge, data } of writes) {
    if (merge) batch.set(doc(db, path), revive(data), { merge: true });
    else batch.update(doc(db, path), revive(data));
  }
  return batch;
}

let env;
let db;
before(async () => (env = await createEnvironment()));
beforeEach(async () => {
  await env.clearFirestore();
  db = dbFor(env, ALICE);
  await createProfileBatch(db).commit();
});
after(() => env.cleanup());

const read = async (path) => (await getDoc(doc(db, path))).data();

describe('saving a round', () => {
  test('the first round of a new account is accepted', async () => {
    await assertSucceeds(batchOf(db, fixture.firstRound).commit());

    const user = await read(`users/${ALICE}`);
    assert.equal(user.totalXp, 30);
    assert.equal(user.dailyXp, 30);
    assert.deepEqual(user.unitProgress, { treble: 1 });
    assert.equal((await read(`publicProfiles/${ALICE}`)).weeklyXp, 30);
    const stat = await read(`users/${ALICE}/skillStats/read_treble_C4`);
    assert.equal(stat.attempts, 6);
    assert.equal(stat.correct, 5);
  });

  test('a second round adds to the first, including confusions', async () => {
    await batchOf(db, fixture.firstRound).commit();
    await assertSucceeds(batchOf(db, fixture.sameDayRound).commit());
    // Interval skills (Phase 7) keep adding to the same confusion counts.
    await assertSucceeds(batchOf(db, fixture.sameDayRound).commit());

    assert.equal((await read(`users/${ALICE}`)).totalXp, 34);
    assert.equal((await read(`users/${ALICE}`)).dailyXp, 34);
    assert.equal((await read(`publicProfiles/${ALICE}`)).weeklyXp, 34);
    assert.equal(
      (await read(`users/${ALICE}/skillStats/read_treble_C4`)).attempts, 10);
    assert.deepEqual(
      (await read(`users/${ALICE}/skillStats/interval_m3`)).confusions,
      { M3: 4, P4: 2 });
  });

  test('a new day and week start their counters over', async () => {
    await batchOf(db, fixture.firstRound).commit();
    await assertSucceeds(batchOf(db, [
      { path: `users/${ALICE}`, merge: false, data: {
        totalXp: { $increment: 200 }, streakCount: 2,
        lastPracticeDate: '2026-11-30', dailyDate: '2026-11-30', dailyXp: 200,
        'unitProgress.treble': 2 } },
      { path: `publicProfiles/${ALICE}`, merge: false,
        data: { weekId: '2026-W49', weeklyXp: 200 } },
    ]).commit());
  });

  test('a daily challenge round with its reward is accepted', async () => {
    await assertSucceeds(batchOf(db, fixture.challengeRound).commit());

    const user = await read(`users/${ALICE}`);
    assert.equal(user.challengeDate, '2026-11-28');
    assert.equal(user.totalXp, 86);
    // It counts toward no unit.
    assert.deepEqual(user.unitProgress, {});
  });

  test('a challenge date must be a date', async () => {
    const writes = structuredClone(fixture.challengeRound);
    writes[0].data.challengeDate = 'today';
    await assertFails(batchOf(db, writes).commit());
  });

  test('a large accidentals round fits in one batch', async () => {
    const skills = [];
    for (const [clef, octaves] of [['treble', [4, 5]], ['bass', [2, 3]]]) {
      for (const octave of octaves) {
        for (const note of ['Cs', 'Db', 'Ds', 'Eb', 'Fs', 'Gb', 'Gs', 'Ab', 'As', 'Bb']) {
          skills.push({
            path: `users/${ALICE}/skillStats/read_${clef}_${note}${octave}`,
            merge: true,
            data: { attempts: { $increment: 1 }, correct: { $increment: 1 },
              updatedAt: '$serverTimestamp' },
          });
        }
      }
    }
    assert.equal(skills.length, 40);
    await assertSucceeds(
      batchOf(db, [...fixture.firstRound.slice(0, 2), ...skills]).commit());
  });

  test('more than 200 XP rejects the whole round, so the app caps it', async () => {
    const writes = structuredClone(fixture.firstRound);
    writes[0].data.totalXp = { $increment: 201 };
    await assertFails(batchOf(db, writes).commit());
    assert.equal(
      await read(`users/${ALICE}/skillStats/read_treble_C4`), undefined);
  });

  test('a rejected round changes nothing', async () => {
    const writes = structuredClone(fixture.firstRound);
    writes.at(-1).data.correct = { $increment: 99 };
    await assertFails(batchOf(db, writes).commit());
    assert.equal((await read(`users/${ALICE}`)).totalXp, 0);
    assert.equal((await read(`publicProfiles/${ALICE}`)).weeklyXp, 0);
  });

  test('another user cannot save into the account', async () => {
    await assertFails(batchOf(dbFor(env, BOB), fixture.firstRound).commit());
  });
});
