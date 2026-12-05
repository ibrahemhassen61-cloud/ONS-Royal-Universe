import { createHash } from 'node:crypto';
import { isNobleDisplayId } from './noble-ids.mjs';

export const ACCOUNT_ID_RANGES = Object.freeze({
  admin: Object.freeze({ first: 1, last: 154 }),
  public: Object.freeze({ first: 1_500_000, last: 9_999_999 }),
});

function inRange(value, range) {
  return Number.isSafeInteger(value) && value >= range.first && value <= range.last;
}

/** Display IDs never grant privileges. Both account and counter commit together. */
export function makeAccountIdRegistry(db) {
  return async function allocate(uid, pool = 'public') {
    if (typeof uid !== 'string' || !uid || uid.length > 128 ||
        !Object.hasOwn(ACCOUNT_ID_RANGES, pool)) {
      throw new Error('Invalid account ID allocation request.');
    }
    const range = ACCOUNT_ID_RANGES[pool];
    const key = createHash('sha256').update(uid).digest('hex');
    const accountRef = db.collection('onsDisplayAccounts').doc(key);
    const counter = db.collection('onsDisplayIdCounters').doc(pool);
    return db.runTransaction(async tx => {
      const existing = (await tx.get(accountRef)).data();
      if (existing) {
        const previous = Object.hasOwn(ACCOUNT_ID_RANGES, existing.pool)
          ? ACCOUNT_ID_RANGES[existing.pool]
          : null;
        if (!previous || !inRange(existing.displayId, previous)) {
          throw new Error('Stored ONS account ID is invalid.');
        }
        if (pool === 'admin' && existing.pool !== pool) {
          throw new Error('This account already has an immutable public ONS ID.');
        }
        return String(existing.displayId);
      }
      const serial = (await tx.get(counter)).data();
      let next = serial == null ? range.first : serial.nextId;
      while (pool === 'public' && inRange(next, range) && isNobleDisplayId(String(next))) {
        next++;
      }
      if (!inRange(next, range)) {
        throw new Error('This ONS ID pool is exhausted or invalid.');
      }
      tx.set(counter, { nextId: next + 1 });
      tx.create(accountRef, { displayId: next, pool, assignedAt: new Date() });
      return String(next);
    });
  };
}
