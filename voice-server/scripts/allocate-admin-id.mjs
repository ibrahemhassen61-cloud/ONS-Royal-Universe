import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { makeAccountIdRegistry } from '../account-ids.mjs';

const projectId = process.env.FIREBASE_PROJECT_ID;
const uid = process.argv[2];
if (!projectId || !uid || process.argv.length !== 3) {
  console.error('Set FIREBASE_PROJECT_ID and pass the existing account UID.');
  process.exit(1);
}
try {
  const app = initializeApp({ projectId, credential: applicationDefault() });
  await getAuth(app).getUser(uid);
  const allocate = makeAccountIdRegistry(getFirestore(app));
  const id = await allocate(uid, 'admin');
  console.log(`Reserved display ID ${id}. No permissions were changed.`);
} catch {
  console.error('Admin display ID allocation failed. Verify project and account before retrying.');
  process.exitCode = 1;
}
