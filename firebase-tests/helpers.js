import { readFileSync } from 'node:fs';
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, serverTimestamp, setDoc, Timestamp, writeBatch } from 'firebase/firestore';

export const ALICE = 'alice';
export const BOB = 'bob';
export const CODE = 'ABCD2345';
export const OTHER_CODE = 'WXYZ6789';

// The same file the Dart contract test compares the app's documents with.
const fixture = JSON.parse(
  readFileSync(new URL('./fixtures/new_profile.json', import.meta.url), 'utf8'),
);

export function createEnvironment() {
  return initializeTestEnvironment({
    // A "demo-" project can never reach real Firebase services.
    projectId: 'demo-rules-test',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
}

export const dbFor = (env, uid) => env.authenticatedContext(uid).firestore();
export const signedOutDb = (env) => env.unauthenticatedContext().firestore();

export const newUser = (changes = {}) => ({
  ...fixture.user,
  createdAt: serverTimestamp(),
  ...changes,
});

/** A user document as already stored, for seeding. */
export const storedUser = (changes = {}) => ({
  ...fixture.user,
  createdAt: Timestamp.fromDate(new Date('2026-11-01T00:00:00Z')),
  ...changes,
});

export const publicProfile = (changes = {}) => ({ ...fixture.publicProfile, ...changes });
export const friendCode = (changes = {}) => ({ ...fixture.friendCode, ...changes });

/** The three documents the app writes together for a new account. */
export function createProfileBatch(db, { uid = ALICE, code = CODE } = {}) {
  const batch = writeBatch(db);
  batch.set(doc(db, 'users', uid), newUser());
  batch.set(doc(db, 'publicProfiles', uid), publicProfile({ friendCode: code }));
  batch.set(doc(db, 'friendCodes', code), friendCode({ uid }));
  return batch;
}

/** Writes documents while skipping the rules. */
export function seed(env, documents) {
  return env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    for (const [path, data] of Object.entries(documents)) {
      await setDoc(doc(db, path), data);
    }
  });
}

export const seedProfile = (env, { user, profile } = {}) =>
  seed(env, {
    [`users/${ALICE}`]: storedUser(user),
    [`publicProfiles/${ALICE}`]: publicProfile(profile),
    [`friendCodes/${CODE}`]: friendCode(),
  });
