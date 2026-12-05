import { createHash } from 'node:crypto';
import { createServer } from 'node:http';
import { access } from 'node:fs/promises';
import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { makeHttpApi } from './api.mjs';
import { makeAccountIdRegistry } from './account-ids.mjs';
import { makeVipIdRegistry } from './vip-ids.mjs';
import { buildVoiceIssuer } from './issuer.mjs';

const projectId = process.env.FIREBASE_PROJECT_ID;
if (!projectId) throw new Error('Set FIREBASE_PROJECT_ID for the dedicated ONS project.');
if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  try {
    await access(process.env.GOOGLE_APPLICATION_CREDENTIALS);
  } catch {
    throw new Error('The configured Firebase credential file is not mounted.');
  }
}
const { default: sdk } = await import('./vendor/zegoServerAssistant.cjs');
const issueToken = buildVoiceIssuer({
  appId: Number(process.env.ZEGO_APP_ID),
  serverSecret: process.env.ZEGO_SERVER_SECRET,
  generateToken04: sdk.generateToken04,
});
const firebase = initializeApp({ projectId, credential: applicationDefault() });
const db = getFirestore(firebase);
const roomRef = id => db.collection('onsVoiceRooms').doc(id);

async function consumeQuota(uid, action) {
  const now = Date.now();
  const windowMs = action === 'create' ? 60 * 60 * 1_000 : 60_000;
  const limit = action === 'create' ? 8 : 16;
  const digest = createHash('sha256').update(uid).digest('hex');
  const ref = db.collection('onsVoiceRateLimits').doc(`${action}_${digest}`);
  return db.runTransaction(async transaction => {
    const existing = (await transaction.get(ref)).data();
    const withinWindow = existing?.expiresAt?.toMillis() > now;
    const count = withinWindow ? existing.count : 0;
    if (count >= limit) return false;
    transaction.set(ref, {
      expiresAt: withinWindow ? existing.expiresAt : new Date(now + windowMs),
      count: count + 1,
    });
    return true;
  });
}

const http = createServer(makeHttpApi({
  verifyIdentity: bearer => getAuth(firebase).verifyIdToken(bearer, true),
  rooms: {
    async create(room) {
      try {
        await roomRef(room.id).create({ ...room, createdAt: new Date() });
        return true;
      } catch (error) {
        if (error?.code === 6) return false;  // Firestore ALREADY_EXISTS.
        throw error;
      }
    },
    async get(id) { return (await roomRef(id).get()).data(); },
  },
  issueToken,
  consumeQuota,
  allocateAccountId: makeAccountIdRegistry(db),
  currentVipId: makeVipIdRegistry(db).current,
  onError: () => console.warn('ONS voice operation temporarily failed.'),
}));
http.headersTimeout = 10_000;
http.requestTimeout = 15_000;
http.listen(Number(process.env.PORT || 8080), '0.0.0.0', () => {
  console.log('ONS voice server ready.');
});
