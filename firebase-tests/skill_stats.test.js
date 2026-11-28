import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, increment, serverTimestamp,
  setDoc, Timestamp, updateDoc,
} from 'firebase/firestore';
import { ALICE, BOB, createEnvironment, dbFor, seed, signedOutDb } from './helpers.js';

let env;
before(async () => (env = await createEnvironment()));
beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

const ref = (skillId, db = dbFor(env, ALICE)) =>
  doc(db, 'users', ALICE, 'skillStats', skillId);
const stat = (changes = {}) => ({
  attempts: 2, correct: 1, updatedAt: serverTimestamp(), ...changes,
});
const seedStat = (skillId, changes) =>
  seed(env, {
    [`users/${ALICE}/skillStats/${skillId}`]: stat({
      updatedAt: Timestamp.fromMillis(0), ...changes,
    }),
  });

describe('skillStats: access', () => {
  test('the owner can create, read, list and delete', async () => {
    await assertSucceeds(setDoc(ref('read_treble_A4'), stat()));
    await assertSucceeds(getDoc(ref('read_treble_A4')));
    await assertSucceeds(getDocs(collection(dbFor(env, ALICE), 'users', ALICE, 'skillStats')));
    await assertSucceeds(deleteDoc(ref('read_treble_A4')));
  });

  for (const [who, db] of [
    ['another user', () => dbFor(env, BOB)],
    ['a signed-out visitor', () => signedOutDb(env)],
  ]) {
    test(`${who} is denied everything`, async () => {
      await seedStat('read_treble_A4');
      await assertFails(getDoc(ref('read_treble_A4', db())));
      await assertFails(getDocs(collection(db(), 'users', ALICE, 'skillStats')));
      await assertFails(setDoc(ref('read_treble_B4', db()), stat()));
      await assertFails(updateDoc(ref('read_treble_A4', db()), stat({ attempts: 3 })));
      await assertFails(deleteDoc(ref('read_treble_A4', db())));
    });
  }
});

describe('skillStats: validation', () => {
  test('accepts every kind of skill ID', async () => {
    for (const id of [
      'read_treble_C4', 'read_treble_Fs4', 'read_bass_Bb2',
      'interval_m2', 'interval_TT', 'interval_P8',
      'chord_maj', 'chord_aug',
    ]) {
      await assertSucceeds(setDoc(ref(id), stat()));
    }
  });

  test('rejects unknown skill IDs', async () => {
    for (const id of ['read_alto_C4', 'read_treble_H4', 'read_treble_C9',
      'interval_m9', 'chord_sus', 'scale_major', 'anything']) {
      await assertFails(setDoc(ref(id), stat()));
    }
  });

  const invalid = {
    'more correct than attempts': { correct: 3 },
    'negative attempts': { attempts: -1, correct: -1 },
    'a decimal count': { correct: 0.5 },
    'a client-chosen time': { updatedAt: Timestamp.fromMillis(0) },
    'an unknown field': { score: 10 },
  };
  for (const [name, changes] of Object.entries(invalid)) {
    test(`rejects ${name}`, async () => {
      await assertFails(setDoc(ref('chord_dim'), stat(changes)));
    });
  }

  test('confusions list only answers of the same kind', async () => {
    await assertSucceeds(setDoc(ref('interval_m3'), stat({ confusions: { M3: 1, P4: 2 } })));
    await assertSucceeds(setDoc(ref('chord_dim'), stat({ confusions: { min: 1 } })));
    await assertSucceeds(setDoc(ref('read_bass_C3'), stat({ confusions: {} })));
    await assertFails(setDoc(ref('interval_m2'), stat({ confusions: { maj: 1 } })));
    await assertFails(setDoc(ref('chord_maj'), stat({ confusions: { m3: 1 } })));
    await assertFails(setDoc(ref('read_bass_D3'), stat({ confusions: { m3: 1 } })));
    await assertFails(setDoc(ref('chord_min'), stat({ confusions: { dim: -1 } })));
    await assertFails(setDoc(ref('chord_aug'), stat({ confusions: { dim: 'x' } })));
    await assertFails(setDoc(ref('interval_P5'), stat({ confusions: [1] })));
  });

  test('counts only increase', async () => {
    await seedStat('interval_m3', { attempts: 5, correct: 3, confusions: { M3: 2 } });
    const target = ref('interval_m3');
    await assertSucceeds(updateDoc(target, {
      attempts: increment(1), 'confusions.M3': increment(1),
      'confusions.P4': increment(1), updatedAt: serverTimestamp(),
    }));
    for (const change of [
      { attempts: 4 },
      { correct: 2 },
      { correct: 7 },
      { 'confusions.M3': 1 },
      { confusions: { P4: 1 } },
      { confusions: {} },
    ]) {
      await assertFails(updateDoc(target, { ...change, updatedAt: serverTimestamp() }));
    }
  });

  test('an update must refresh the server time', async () => {
    await seedStat('chord_maj');
    await assertFails(updateDoc(ref('chord_maj'), { attempts: increment(1) }));
  });
});
