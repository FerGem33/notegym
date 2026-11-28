import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, increment, query, runTransaction,
  setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore';
import {
  ALICE, BOB, CODE, OTHER_CODE, createEnvironment, createProfileBatch, dbFor,
  friendCode, newUser, publicProfile, seed, seedProfile, signedOutDb,
} from './helpers.js';

let env;
before(async () => (env = await createEnvironment()));
beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

const aliceDb = () => dbFor(env, ALICE);
const profileRef = (db = aliceDb()) => doc(db, 'publicProfiles', ALICE);
const codeRef = (code = CODE, db = aliceDb()) => doc(db, 'friendCodes', code);

/** Writes a profile and its code entry together. */
function pairBatch(db, { uid = ALICE, code = CODE, profile = {}, entry = {} } = {}) {
  const batch = writeBatch(db);
  batch.set(doc(db, 'publicProfiles', uid), publicProfile({ friendCode: code, ...profile }));
  batch.set(doc(db, 'friendCodes', code), friendCode({ uid, ...entry }));
  return batch;
}

describe('new account', () => {
  test('the three documents can be created in one batch', async () => {
    await assertSucceeds(createProfileBatch(aliceDb()).commit());
  });

  test('the same writes work in a transaction, as the app does them', async () => {
    const db = aliceDb();
    await assertSucceeds(runTransaction(db, async (transaction) => {
      await transaction.get(doc(db, 'users', ALICE));
      await transaction.get(profileRef(db));
      await transaction.get(codeRef(CODE, db));
      transaction.set(doc(db, 'users', ALICE), newUser());
      transaction.set(profileRef(db), publicProfile());
      transaction.set(codeRef(CODE, db), friendCode());
    }));
  });

  // What the app does on every later sign-in.
  for (const [name, changes] of [['reads only', null], ['updates only the language', { language: 'en' }]]) {
    test(`a transaction on an existing profile that ${name}`, async () => {
      await seedProfile(env);
      const db = aliceDb();
      await assertSucceeds(runTransaction(db, async (transaction) => {
        await transaction.get(doc(db, 'users', ALICE));
        await transaction.get(profileRef(db));
        await transaction.get(codeRef(CODE, db));
        if (changes) transaction.update(doc(db, 'users', ALICE), changes);
      }));
    });
  }

  test('a transaction may skip a code that is taken', async () => {
    await seed(env, { [`friendCodes/${OTHER_CODE}`]: friendCode({ uid: BOB }) });
    const db = aliceDb();
    await assertSucceeds(runTransaction(db, async (transaction) => {
      await transaction.get(codeRef(OTHER_CODE, db));
      await transaction.get(codeRef(CODE, db));
      transaction.set(doc(db, 'users', ALICE), newUser());
      transaction.set(profileRef(db), publicProfile());
      transaction.set(codeRef(CODE, db), friendCode());
    }));
  });

  test('cannot be created for another user, or signed out', async () => {
    await assertFails(createProfileBatch(dbFor(env, BOB), { uid: ALICE }).commit());
    await assertFails(createProfileBatch(signedOutDb(env)).commit());
  });
});

describe('publicProfiles', () => {
  test('only the owner can read, until Phase 10', async () => {
    await seedProfile(env);
    await assertSucceeds(getDoc(profileRef()));
    await assertFails(getDoc(profileRef(dbFor(env, BOB))));
    await assertFails(getDoc(profileRef(signedOutDb(env))));
    await assertFails(getDocs(collection(aliceDb(), 'publicProfiles')));
  });

  test('cannot be created without its code entry', async () => {
    await assertFails(setDoc(profileRef(), publicProfile()));
  });

  test('cannot claim a code that belongs to someone else', async () => {
    await seed(env, { [`friendCodes/${CODE}`]: friendCode({ uid: BOB }) });
    await assertFails(setDoc(profileRef(), publicProfile()));
  });

  const invalid = {
    'an unknown field': { email: 'a@example.com' },
    'a bad name': { displayName: ' A' },
    'starting weekly XP': { weeklyXp: 1 },
    'a bad week': { weekId: '2026-W54' },
    'a week without padding': { weekId: '2026-W5' },
  };
  for (const [name, profile] of Object.entries(invalid)) {
    test(`rejects ${name}`, async () => {
      const entry = profile.displayName ? { displayName: profile.displayName } : {};
      await assertFails(pairBatch(aliceDb(), { profile, entry }).commit());
    });
  }

  for (const code of ['ABC2345', 'ABCD23456', 'abcd2345', 'ABCD2340', 'ABCDEFGO',
    'ABCDEFGI', 'ABCDEFGL', 'ABCD234-']) {
    test(`rejects the friend code ${code}`, async () => {
      await assertFails(pairBatch(aliceDb(), { code }).commit());
    });
  }

  test('weekly XP grows by at most 200 and starts over each week', async () => {
    await seedProfile(env, { profile: { weeklyXp: 100 } });
    await assertSucceeds(updateDoc(profileRef(), { weeklyXp: increment(200) }));
    await assertFails(updateDoc(profileRef(), { weeklyXp: increment(201) }));
    await assertFails(updateDoc(profileRef(), { weeklyXp: increment(-1) }));
    await assertFails(updateDoc(profileRef(), { weekId: '2026-W49', weeklyXp: 201 }));
    await assertFails(updateDoc(profileRef(), { weekId: '2026-W49', weeklyXp: -1 }));
    await assertSucceeds(updateDoc(profileRef(), { weekId: '2026-W49', weeklyXp: 12 }));
  });

  test('the name and code never change', async () => {
    await seedProfile(env);
    await assertFails(updateDoc(profileRef(), { displayName: 'Other' }));
    await assertFails(updateDoc(profileRef(), { friendCode: OTHER_CODE }));
    await assertFails(updateDoc(profileRef(), { extra: 1 }));
  });

  test('other users cannot update or delete it', async () => {
    await seedProfile(env);
    await assertFails(updateDoc(profileRef(dbFor(env, BOB)), { weeklyXp: 1 }));
    await assertFails(deleteDoc(profileRef(dbFor(env, BOB))));
  });

  test('can be deleted only together with its code', async () => {
    await seedProfile(env);
    await assertFails(deleteDoc(profileRef()));
    const db = aliceDb();
    const batch = writeBatch(db);
    batch.delete(codeRef(CODE, db));
    batch.delete(profileRef(db));
    await assertSucceeds(batch.commit());
  });

  test('can be deleted after its code, so deletion can be retried', async () => {
    await seedProfile(env);
    await assertSucceeds(deleteDoc(codeRef()));
    await assertSucceeds(deleteDoc(profileRef()));
  });
});

describe('friendCodes', () => {
  test('any signed-in user can look up one code', async () => {
    await seedProfile(env);
    await assertSucceeds(getDoc(codeRef(CODE, dbFor(env, BOB))));
    await assertSucceeds(getDoc(codeRef(OTHER_CODE, dbFor(env, BOB))));
    await assertFails(getDoc(codeRef(CODE, signedOutDb(env))));
  });

  test('nobody can list codes, even their own', async () => {
    await seedProfile(env);
    await assertFails(getDocs(collection(aliceDb(), 'friendCodes')));
    await assertFails(getDocs(query(
      collection(aliceDb(), 'friendCodes'), where('uid', '==', ALICE))));
  });

  test('one user cannot reserve more codes', async () => {
    await seedProfile(env);
    await assertFails(setDoc(codeRef(OTHER_CODE), friendCode()));
  });

  test('a code needs a matching profile', async () => {
    await assertFails(setDoc(codeRef(), friendCode()));
  });

  test('a used code cannot be taken over', async () => {
    await createProfileBatch(aliceDb()).commit();
    const bob = dbFor(env, BOB);
    await assertFails(pairBatch(bob, { uid: BOB }).commit());
    await assertFails(setDoc(codeRef(CODE, bob), friendCode({ uid: BOB })));
  });

  test('the name must match the profile', async () => {
    await assertFails(pairBatch(aliceDb(), { entry: { displayName: 'Famous' } }).commit());
  });

  test('rejects unknown fields and another owner', async () => {
    await assertFails(pairBatch(aliceDb(), { entry: { email: 'a@example.com' } }).commit());
    await assertFails(pairBatch(aliceDb(), { entry: { uid: BOB } }).commit());
  });

  test('a missing code entry can be restored from the profile', async () => {
    await seed(env, { [`publicProfiles/${ALICE}`]: publicProfile() });
    await assertSucceeds(setDoc(codeRef(), friendCode()));
  });

  test('cannot be changed, and only its owner can delete it', async () => {
    await seedProfile(env);
    await assertFails(updateDoc(codeRef(), { displayName: 'Ana' + ' B' }));
    await assertFails(deleteDoc(codeRef(CODE, dbFor(env, BOB))));
    await assertFails(deleteDoc(codeRef(CODE, signedOutDb(env))));
    await assertSucceeds(deleteDoc(codeRef()));
  });
});

describe('everything else is denied', () => {
  test('friendships stay closed until Phase 10, even for members', async () => {
    await seed(env, { 'friendships/alice_bob': { members: [ALICE, BOB], status: 'pending' } });
    const target = doc(aliceDb(), 'friendships', 'alice_bob');
    await assertFails(getDoc(target));
    await assertFails(getDocs(query(
      collection(aliceDb(), 'friendships'), where('members', 'array-contains', ALICE))));
    await assertFails(setDoc(doc(aliceDb(), 'friendships', 'alice_carol'), {
      members: [ALICE, 'carol'], requestedBy: ALICE, status: 'pending',
    }));
    await assertFails(updateDoc(target, { status: 'accepted' }));
    await assertFails(deleteDoc(target));
  });

  test('unknown collections and nested paths are closed', async () => {
    for (const path of ['anything/doc', `users/${ALICE}/other/doc`,
      `publicProfiles/${ALICE}/other/doc`, `friendCodes/${CODE}/other/doc`]) {
      await assertFails(setDoc(doc(aliceDb(), path), { a: 1 }));
      await assertFails(getDoc(doc(aliceDb(), path)));
    }
  });
});
