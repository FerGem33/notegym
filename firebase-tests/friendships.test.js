import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, deleteField, doc, getDoc, getDocs, onSnapshot, query,
  runTransaction, serverTimestamp, setDoc, Timestamp, updateDoc, where, writeBatch,
} from 'firebase/firestore';
import {
  ALICE, BOB, CODE, OTHER_CODE, createEnvironment, dbFor, friendCode,
  publicProfile, seed, signedOutDb, storedUser,
} from './helpers.js';

// The same file the Dart contract test compares the app's request with.
const fixture = JSON.parse(
  readFileSync(new URL('./fixtures/friend_request.json', import.meta.url), 'utf8'),
);

const CAROL = 'carol';
const CAROL_CODE = 'QRST4567';
const PAIR = fixture.pairId;

let env;
before(async () => (env = await createEnvironment()));
after(() => env.cleanup());

const account = (uid, name, code) => ({
  [`users/${uid}`]: storedUser({ displayName: name }),
  [`publicProfiles/${uid}`]: publicProfile({ displayName: name, friendCode: code }),
  [`friendCodes/${code}`]: friendCode({ uid, displayName: name }),
});

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, {
    ...account(ALICE, 'Ana', CODE),
    ...account(BOB, 'Beto', OTHER_CODE),
    ...account(CAROL, 'Caro', CAROL_CODE),
  });
});

const newRequest = (changes = {}) => ({
  ...fixture.request,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...changes,
});

const earlier = Timestamp.fromDate(new Date('2026-11-01T00:00:00Z'));
const seedFriendship = (changes = {}) => seed(env, {
  [`friendships/${PAIR}`]: {
    ...fixture.request, createdAt: earlier, updatedAt: earlier, ...changes,
  },
});

const ref = (uid, pair = PAIR) => doc(dbFor(env, uid), 'friendships', pair);
const profileOf = (viewer, owner) => doc(dbFor(env, viewer), 'publicProfiles', owner);
const mine = (uid, listed = uid) => query(
  collection(dbFor(env, uid), 'friendships'), where('members', 'array-contains', listed));

const accept = (changes = {}) => ({ status: 'accepted', updatedAt: serverTimestamp(), ...changes });

describe('sending a request', () => {
  test('works in a transaction that looks up the code, as the app does it', async () => {
    const db = dbFor(env, ALICE);
    await assertSucceeds(runTransaction(db, async (transaction) => {
      await transaction.get(doc(db, 'friendCodes', OTHER_CODE));
      transaction.set(doc(db, 'friendships', PAIR), newRequest());
    }));
  });

  test('works when the requester sorts second', async () => {
    await assertSucceeds(setDoc(ref(BOB), newRequest({ requestedBy: BOB })));
  });

  test('is denied signed out', async () => {
    await assertFails(setDoc(doc(signedOutDb(env), 'friendships', PAIR), newRequest()));
  });

  test('is denied for a pair the writer is not part of', async () => {
    await assertFails(setDoc(ref(CAROL), newRequest()));
    await assertFails(setDoc(ref(CAROL), newRequest({ requestedBy: CAROL })));
  });

  const invalid = {
    'on behalf of the other user': [PAIR, { requestedBy: BOB }],
    'already accepted': [PAIR, { status: 'accepted' }],
    'an unknown status': [PAIR, { status: 'blocked' }],
    'an unknown field': [PAIR, { note: 'hi' }],
    'unsorted members': ['bob_alice', { members: [BOB, ALICE] }],
    'a pair ID that does not match': ['alice_carol', {}],
    'a reversed pair ID': ['bob_alice', {}],
    'one member': ['alice_alice', { members: [ALICE, ALICE], names: { alice: 'Ana' } }],
    'three members': [PAIR, { members: [ALICE, BOB, CAROL] }],
    'a repeated third member': [PAIR, { members: [ALICE, BOB, BOB] }],
    'members that are not a list': [PAIR, { members: 'alice_bob' }],
    'a wrong own name': [PAIR, { names: { alice: 'Famous', bob: 'Beto' } }],
    'a wrong name for the recipient': [PAIR, { names: { alice: 'Ana', bob: 'Famous' } }],
    'a missing name': [PAIR, { names: { alice: 'Ana' } }],
    'an extra name': [PAIR, { names: { alice: 'Ana', bob: 'Beto', carol: 'Caro' } }],
    'names for other users': [PAIR, { names: { alice: 'Ana', carol: 'Caro' } }],
    'a client creation time': [PAIR, { createdAt: earlier }],
    'a client update time': [PAIR, { updatedAt: earlier }],
  };
  for (const [name, [pair, changes]] of Object.entries(invalid)) {
    test(`is denied: ${name}`, async () => {
      await assertFails(setDoc(ref(ALICE, pair), newRequest(changes)));
    });
  }

  for (const field of Object.keys(fixture.request)) {
    test(`is denied without ${field}`, async () => {
      const data = newRequest();
      delete data[field];
      await assertFails(setDoc(ref(ALICE), data));
    });
  }

  test('to oneself is denied', async () => {
    await assertFails(setDoc(ref(ALICE, 'alice_alice'), newRequest({
      members: [ALICE, ALICE], names: { alice: 'Ana', x: 'Ana' },
    })));
  });

  test('to an account that does not exist is denied', async () => {
    await assertFails(setDoc(ref(ALICE, 'alice_zed'), newRequest({
      members: [ALICE, 'zed'], names: { alice: 'Ana', zed: 'Zed' },
    })));
  });

  // Account deletion removes the code first.
  test('to an account without its friend code is denied', async () => {
    await env.withSecurityRulesDisabled((context) =>
      deleteDoc(doc(context.firestore(), 'friendCodes', OTHER_CODE)));
    await assertFails(setDoc(ref(ALICE), newRequest()));
  });

  test('to an account whose code now belongs to someone else is denied', async () => {
    await seed(env, { [`friendCodes/${OTHER_CODE}`]: friendCode({ uid: CAROL, displayName: 'Beto' }) });
    await assertFails(setDoc(ref(ALICE), newRequest()));
  });

  test('cannot replace an existing friendship, from either side', async () => {
    await seedFriendship({ status: 'accepted' });
    await assertFails(setDoc(ref(ALICE), newRequest()));
    await assertFails(setDoc(ref(BOB), newRequest({ requestedBy: BOB })));
  });
});

describe('accepting', () => {
  beforeEach(() => seedFriendship());

  test('the recipient can accept, in a transaction as the app does it', async () => {
    const db = dbFor(env, BOB);
    await assertSucceeds(runTransaction(db, async (transaction) => {
      await transaction.get(doc(db, 'friendships', PAIR));
      transaction.update(doc(db, 'friendships', PAIR), accept());
    }));
  });

  test('the requester cannot accept', async () => {
    await assertFails(updateDoc(ref(ALICE), accept()));
  });

  test('strangers and signed-out users cannot accept', async () => {
    await assertFails(updateDoc(ref(CAROL), accept()));
    await assertFails(updateDoc(doc(signedOutDb(env), 'friendships', PAIR), accept()));
  });

  test('changes nothing but the status and time', async () => {
    await assertFails(updateDoc(ref(BOB), accept({ requestedBy: BOB })));
    await assertFails(updateDoc(ref(BOB), accept({ 'names.alice': 'Other' })));
    await assertFails(updateDoc(ref(BOB), accept({ members: [ALICE, CAROL] })));
    await assertFails(updateDoc(ref(BOB), accept({ createdAt: serverTimestamp() })));
    await assertFails(updateDoc(ref(BOB), accept({ extra: 1 })));
    await assertFails(updateDoc(ref(BOB), accept({ names: deleteField() })));
  });

  test('needs the server time', async () => {
    await assertFails(updateDoc(ref(BOB), { status: 'accepted' }));
    await assertFails(updateDoc(ref(BOB), accept({ updatedAt: earlier })));
  });

  test('cannot set another status', async () => {
    await assertFails(updateDoc(ref(BOB), accept({ status: 'blocked' })));
    await assertFails(updateDoc(ref(BOB), accept({ status: 'pending' })));
  });

  test('an accepted friendship cannot be changed again', async () => {
    await updateDoc(ref(BOB), accept());
    await assertFails(updateDoc(ref(BOB), accept()));
    await assertFails(updateDoc(ref(BOB), accept({ status: 'pending' })));
    await assertFails(updateDoc(ref(ALICE), accept({ status: 'pending' })));
  });
});

describe('reading and removing', () => {
  for (const status of ['pending', 'accepted']) {
    test(`members read and list a ${status} friendship; others cannot`, async () => {
      await seedFriendship({ status });
      for (const uid of [ALICE, BOB]) {
        await assertSucceeds(getDoc(ref(uid)));
        await assertSucceeds(getDocs(mine(uid)));
      }
      await assertFails(getDoc(ref(CAROL)));
      await assertFails(getDoc(doc(signedOutDb(env), 'friendships', PAIR)));
      await assertFails(getDocs(mine(CAROL, ALICE)));
      await assertFails(getDocs(collection(dbFor(env, ALICE), 'friendships')));
    });

    test(`either member can delete a ${status} friendship; others cannot`, async () => {
      await seedFriendship({ status });
      await assertFails(deleteDoc(ref(CAROL)));
      await assertFails(deleteDoc(doc(signedOutDb(env), 'friendships', PAIR)));
      await assertSucceeds(deleteDoc(ref(BOB)));
      await seedFriendship({ status });
      await assertSucceeds(deleteDoc(ref(ALICE)));
    });
  }

  test('a user without friendships can list their own', async () => {
    await assertSucceeds(getDocs(mine(CAROL)));
  });

  test('can be requested again after removal', async () => {
    await seedFriendship({ status: 'accepted' });
    await deleteDoc(ref(BOB));
    await assertSucceeds(setDoc(ref(ALICE), newRequest()));
  });
});

describe('public profiles of friends', () => {
  test('strangers cannot read them', async () => {
    await assertFails(getDoc(profileOf(BOB, ALICE)));
    await assertFails(getDoc(profileOf(ALICE, BOB)));
  });

  test('a pending request gives neither side access', async () => {
    await seedFriendship();
    await assertFails(getDoc(profileOf(ALICE, BOB)));
    await assertFails(getDoc(profileOf(BOB, ALICE)));
  });

  test('accepted friends can read each other, and nobody else', async () => {
    await seedFriendship({ status: 'accepted' });
    await assertSucceeds(getDoc(profileOf(ALICE, BOB)));
    await assertSucceeds(getDoc(profileOf(BOB, ALICE)));
    await assertFails(getDoc(profileOf(CAROL, ALICE)));
    await assertFails(getDoc(profileOf(CAROL, BOB)));
    await assertFails(getDoc(profileOf(ALICE, CAROL)));
    await assertFails(getDoc(doc(signedOutDb(env), 'publicProfiles', ALICE)));
  });

  test('friends cannot list, change or delete them', async () => {
    await seedFriendship({ status: 'accepted' });
    await assertFails(getDocs(collection(dbFor(env, ALICE), 'publicProfiles')));
    await assertFails(updateDoc(profileOf(ALICE, BOB), { weeklyXp: 1 }));
    await assertFails(deleteDoc(profileOf(ALICE, BOB)));
  });

  test('friendship gives no access to private data', async () => {
    await seedFriendship({ status: 'accepted' });
    const db = dbFor(env, ALICE);
    await assertFails(getDoc(doc(db, 'users', BOB)));
    await assertFails(getDocs(collection(db, 'users', BOB, 'skillStats')));
  });

  test('access ends when the friendship is removed', async () => {
    await seedFriendship({ status: 'accepted' });
    await deleteDoc(ref(ALICE));
    await assertFails(getDoc(profileOf(ALICE, BOB)));
    await assertFails(getDoc(profileOf(BOB, ALICE)));
  });

  // A document that only looks like the right friendship.
  test('a friendship stored with other members gives no access', async () => {
    await seedFriendship({ status: 'accepted', members: [CAROL, 'dan'] });
    await assertFails(getDoc(profileOf(ALICE, BOB)));
  });

  test('a friend sees weekly XP change live', async () => {
    await seedFriendship({ status: 'accepted' });
    const seen = [];
    let stop;
    const updated = new Promise((resolve, reject) => {
      stop = onSnapshot(profileOf(ALICE, BOB), (snapshot) => {
        seen.push(snapshot.data().weeklyXp);
        if (seen.at(-1) === 30) resolve();
      }, reject);
    });
    await updateDoc(profileOf(BOB, BOB), { weeklyXp: 30 });
    await updated;
    stop();
  });
});

// The order the app deletes in (lib/features/profile/domain/delete_account.dart).
describe('account deletion', () => {
  const skills = ['read_treble_A4', 'interval_M3', 'chord_maj'];

  beforeEach(async () => {
    await seedFriendship({ status: 'accepted' });
    await seed(env, {
      'friendships/alice_carol': {
        members: [ALICE, CAROL], requestedBy: CAROL, status: 'pending',
        names: { alice: 'Ana', carol: 'Caro' }, createdAt: earlier, updatedAt: earlier,
      },
      ...Object.fromEntries(skills.map((id) =>
        [`users/${ALICE}/skillStats/${id}`, { attempts: 1, correct: 1, updatedAt: earlier }])),
    });
  });

  test('the owner can remove everything listed in the data model', async () => {
    const db = dbFor(env, ALICE);
    await assertSucceeds(getDoc(doc(db, 'publicProfiles', ALICE)));
    await assertSucceeds(getDoc(doc(db, 'friendCodes', CODE)));
    await assertSucceeds(deleteDoc(doc(db, 'friendCodes', CODE)));
    const friendships = await assertSucceeds(getDocs(mine(ALICE)));
    for (const snapshot of friendships.docs) await assertSucceeds(deleteDoc(snapshot.ref));
    const stats = await assertSucceeds(getDocs(collection(db, 'users', ALICE, 'skillStats')));
    const batch = writeBatch(db);
    for (const snapshot of stats.docs) batch.delete(snapshot.ref);
    await assertSucceeds(batch.commit());
    await assertSucceeds(deleteDoc(doc(db, 'publicProfiles', ALICE)));
    await assertSucceeds(deleteDoc(doc(db, 'users', ALICE)));

    await env.withSecurityRulesDisabled(async (context) => {
      const admin = context.firestore();
      const paths = [`users/${ALICE}`, `publicProfiles/${ALICE}`, `friendCodes/${CODE}`,
        `friendships/${PAIR}`, 'friendships/alice_carol',
        ...skills.map((id) => `users/${ALICE}/skillStats/${id}`)];
      for (const path of paths) {
        const left = await getDoc(doc(admin, path));
        if (left.exists()) throw new Error(`still there: ${path}`);
      }
      // Nothing of the others was touched.
      for (const path of [`users/${BOB}`, `publicProfiles/${BOB}`, `friendCodes/${OTHER_CODE}`]) {
        if (!(await getDoc(doc(admin, path))).exists()) throw new Error(`removed: ${path}`);
      }
    });
  });

  test('can run again once everything is gone', async () => {
    await env.clearFirestore();
    const db = dbFor(env, ALICE);
    // What the app reads first to find out what is left.
    await assertSucceeds(getDoc(doc(db, 'publicProfiles', ALICE)));
    await assertSucceeds(getDocs(mine(ALICE)));
    await assertSucceeds(getDocs(collection(db, 'users', ALICE, 'skillStats')));
    await assertSucceeds(deleteDoc(doc(db, 'users', ALICE)));
  });

  // Why the app checks before deleting.
  test('deleting something already gone is denied', async () => {
    await env.clearFirestore();
    const db = dbFor(env, ALICE);
    await assertFails(deleteDoc(doc(db, 'publicProfiles', ALICE)));
    await assertFails(deleteDoc(doc(db, 'friendCodes', CODE)));
    await assertFails(deleteDoc(ref(ALICE)));
  });

  test('another user cannot delete any of it', async () => {
    const db = dbFor(env, BOB);
    await assertFails(deleteDoc(doc(db, 'users', ALICE)));
    await assertFails(deleteDoc(doc(db, 'publicProfiles', ALICE)));
    await assertFails(deleteDoc(doc(db, 'friendCodes', CODE)));
    await assertFails(deleteDoc(doc(db, 'users', ALICE, 'skillStats', skills[0])));
    await assertFails(deleteDoc(ref(BOB, 'alice_carol')));
  });
});
