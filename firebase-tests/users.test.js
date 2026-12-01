import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, deleteField, doc, getDoc, getDocs, increment,
  serverTimestamp, setDoc, Timestamp, updateDoc,
} from 'firebase/firestore';
import {
  ALICE, BOB, createEnvironment, dbFor, newUser, seed, signedOutDb, storedUser,
} from './helpers.js';

let env;
before(async () => (env = await createEnvironment()));
beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

const alice = () => doc(dbFor(env, ALICE), 'users', ALICE);
const seedUser = (changes) => seed(env, { [`users/${ALICE}`]: storedUser(changes) });

describe('users: access', () => {
  test('the owner can create, read, update and delete', async () => {
    await assertSucceeds(setDoc(alice(), newUser()));
    await assertSucceeds(getDoc(alice()));
    await assertSucceeds(updateDoc(alice(), { language: 'en' }));
    await assertSucceeds(deleteDoc(alice()));
  });

  test('the owner can check for a missing document', async () => {
    await assertSucceeds(getDoc(alice()));
  });

  test('another user is denied everything', async () => {
    await seedUser();
    const target = doc(dbFor(env, BOB), 'users', ALICE);
    await assertFails(getDoc(target));
    await assertFails(setDoc(target, newUser()));
    await assertFails(updateDoc(target, { language: 'en' }));
    await assertFails(deleteDoc(target));
  });

  test('a signed-out visitor is denied everything', async () => {
    await seedUser();
    const target = doc(signedOutDb(env), 'users', ALICE);
    await assertFails(getDoc(target));
    await assertFails(setDoc(target, newUser()));
    await assertFails(updateDoc(target, { language: 'en' }));
    await assertFails(deleteDoc(target));
  });

  test('nobody can list users', async () => {
    await seedUser();
    await assertFails(getDocs(collection(dbFor(env, ALICE), 'users')));
  });
});

describe('users: creation', () => {
  const invalid = {
    'an unknown field': { admin: true },
    'an email': { email: 'a@example.com' },
    'a short name': { displayName: 'A' },
    'a long name': { displayName: 'a'.repeat(25) },
    'a name with outer spaces': { displayName: ' Ana ' },
    'a blank name': { displayName: '   ' },
    'a name with a line break': { displayName: 'An\na' },
    'a numeric name': { displayName: 42 },
    // The same list as validators_test.dart.
    ...Object.fromEntries(
      [0x061c, 0x180e, 0x200b, 0x200e, 0x200f, 0x2028, 0x2029, 0x202a, 0x202e,
        0x2060, 0x2064, 0x2066, 0x2069, 0xfeff].map((code) => [
        `a name with U+${code.toString(16)} inside`,
        { displayName: `An${String.fromCharCode(code)}a` },
      ])),
    'an unsupported language': { language: 'fr' },
    'starting XP': { totalXp: 10 },
    'a starting streak': { streakCount: 1 },
    'starting daily XP': { dailyXp: 5 },
    'a starting practice date': { lastPracticeDate: '2026-11-28' },
    'unlocked units': { unitProgress: { treble: 3 } },
    'a client-chosen creation time': { createdAt: Timestamp.fromMillis(0) },
    'a text XP value': { totalXp: '0' },
  };
  for (const [name, changes] of Object.entries(invalid)) {
    test(`rejects ${name}`, async () => {
      await assertFails(setDoc(alice(), newUser(changes)));
    });
  }

  test('rejects a missing field', async () => {
    const data = newUser();
    delete data.language;
    await assertFails(setDoc(alice(), data));
  });

  test('accepts the name limits and accented letters', async () => {
    for (const displayName of ['Al', 'a'.repeat(24), 'José Ñandú', 'ñ'.repeat(24),
      '👩\u200D🎤 Ana', 'می\u200Cخواهم', "Zoë O'Hara-山田"]) {
      await env.clearFirestore();
      await assertSucceeds(setDoc(alice(), newUser({ displayName })));
    }
  });
});

// Rules count UTF-16 units. AuthValidators.displayName must agree, or the app
// would accept names whose profile can't be created.
describe('users: how name length is counted', () => {
  for (const [name, displayName, allowed] of [
    ['12 emoji (24 units)', '🎵'.repeat(12), true],
    ['13 emoji (26 units)', '🎵'.repeat(13), false],
    ['1 emoji (2 units)', '🎵', true],
  ]) {
    test(`${allowed ? 'accepts' : 'rejects'} ${name}`, async () => {
      await (allowed ? assertSucceeds : assertFails)(
        setDoc(alice(), newUser({ displayName })));
    });
  }
});

describe('users: updates', () => {
  test('XP may grow by at most 200 per write and never shrink', async () => {
    await seedUser({ totalXp: 500 });
    await assertSucceeds(updateDoc(alice(), { totalXp: increment(200) }));
    await assertFails(updateDoc(alice(), { totalXp: increment(201) }));
    await assertFails(updateDoc(alice(), { totalXp: increment(-1) }));
    await assertFails(updateDoc(alice(), { totalXp: 700.5 }));
  });

  test('a streak stays, grows by one or restarts', async () => {
    await seedUser({ streakCount: 5 });
    await assertSucceeds(updateDoc(alice(), { streakCount: 5 }));
    await assertSucceeds(updateDoc(alice(), { streakCount: 6 }));
    await assertFails(updateDoc(alice(), { streakCount: 8 }));
    await assertFails(updateDoc(alice(), { streakCount: 4 }));
    await assertFails(updateDoc(alice(), { streakCount: 0 }));
    await assertSucceeds(updateDoc(alice(), { streakCount: 1 }));
  });

  test('daily XP is limited and starts over with a new date', async () => {
    await seedUser({ dailyDate: '2026-11-28', dailyXp: 300 });
    await assertSucceeds(updateDoc(alice(), { dailyXp: 500 }));
    await assertFails(updateDoc(alice(), { dailyXp: 701 }));
    await assertFails(updateDoc(alice(), { dailyXp: 400 }));
    await assertFails(updateDoc(alice(), { dailyDate: '2026-11-29', dailyXp: 201 }));
    await assertFails(updateDoc(alice(), { dailyDate: '2026-11-29', dailyXp: -1 }));
    await assertSucceeds(updateDoc(alice(), { dailyDate: '2026-11-29', dailyXp: 20 }));
  });

  test('dates must be YYYY-MM-DD or empty', async () => {
    await seedUser();
    for (const field of ['lastPracticeDate', 'dailyDate', 'challengeDate']) {
      await assertSucceeds(updateDoc(alice(), { [field]: '2026-12-01' }));
      for (const bad of ['2026-13-01', '2026-12-32', '26-12-01', 'today', 20261201]) {
        await assertFails(updateDoc(alice(), { [field]: bad }));
      }
    }
  });

  test('unit progress allows only known units from 0 to 3', async () => {
    await seedUser();
    await assertSucceeds(updateDoc(alice(), {
      unitProgress: { treble: 3, bass: 0, accidentals: 1, intervals: 2, chords: 3 },
    }));
    for (const unitProgress of [
      { treble: 4 }, { bass: -1 }, { chords: 1.5 }, { chords: '1' }, { scales: 1 }, 'all',
    ]) {
      await assertFails(updateDoc(alice(), { unitProgress }));
    }
  });

  test('the name and creation time never change', async () => {
    await seedUser();
    await assertFails(updateDoc(alice(), { displayName: 'Other' }));
    await assertFails(updateDoc(alice(), { createdAt: serverTimestamp() }));
  });

  test('rejects unknown and removed fields', async () => {
    await seedUser();
    await assertFails(updateDoc(alice(), { admin: true }));
    await assertFails(updateDoc(alice(), { totalXp: deleteField() }));
  });
});
