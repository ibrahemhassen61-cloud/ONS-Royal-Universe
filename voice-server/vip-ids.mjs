import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { isNobleDisplayId } from './noble-ids.mjs';

const entries = JSON.parse(readFileSync(new URL('./vip-ids.json', import.meta.url), 'utf8'));
const values = entries.flatMap(group => group.ids);
if (values.length !== 100 || new Set(values).size !== 100 ||
    values.some(id => !/^1[0-4][0-9]{5}$/.test(id) || isNobleDisplayId(id))) {
  throw new Error('The ONS VIP catalogue must contain 100 unique reserved IDs.');
}
const catalogue = new Set(values);
export const VIP_ID_DURATION_MS = 30 * 24 * 60 * 60 * 1_000;

function accountKey(uid) {
  if (typeof uid !== 'string' || !uid || uid.length > 128) throw new Error('Invalid account.');
  return createHash('sha256').update(uid).digest('hex');
}

function active(lease, now) {
  return lease && Number.isSafeInteger(lease.expiresAtMs) && lease.expiresAtMs > now;
}

export function makeVipIdRegistry(db, clock = Date.now) {
  const byNumber = db.collection('onsVipIdsByNumber');
  const byAccount = db.collection('onsVipIdsByAccount');
  const verifiedGrants = db.collection('onsVerifiedVipIdGrants');

  async function current(uid) {
    const key = accountKey(uid);
    return db.runTransaction(async tx => {
      const assignment = (await tx.get(byAccount.doc(key))).data();
      if (!active(assignment, clock()) || !catalogue.has(assignment.displayId)) return null;
      const holder = (await tx.get(byNumber.doc(assignment.displayId))).data();
      if (!active(holder, clock()) || holder.accountKey !== key ||
          holder.expiresAtMs !== assignment.expiresAtMs) return null;
      return { displayId: assignment.displayId, expiresAtMs: assignment.expiresAtMs };
    });
  }

  // Internal server workflow only. No public route can reserve or write a grant.
  async function reserveFromVerifiedGrant(uid, displayId, grantId) {
    const key = accountKey(uid);
    if (!catalogue.has(displayId) || typeof grantId !== 'string' ||
        !/^[a-zA-Z0-9_-]{10,120}$/.test(grantId)) {
      throw new Error('Invalid VIP ID grant.');
    }
    const numberRef = byNumber.doc(displayId);
    const accountRef = byAccount.doc(key);
    const grantRef = verifiedGrants.doc(grantId);
    return db.runTransaction(async tx => {
      const now = clock();
      const grant = (await tx.get(grantRef)).data();
      if (!grant || grant.type !== 'vip_display_id' || grant.verified !== true ||
          grant.accountKey !== key || grant.displayId !== displayId) {
        throw new Error('A verified VIP entitlement is required.');
      }
      if (Number.isSafeInteger(grant.usedExpiresAtMs)) {
        // Replaying a consumed receipt never grants a new lease.
        return { displayId, expiresAtMs: grant.usedExpiresAtMs };
      }
      const owner = (await tx.get(numberRef)).data();
      const existing = (await tx.get(accountRef)).data();
      if (active(owner, now) || active(existing, now)) {
        throw new Error('The number or account already has an active 30-day assignment.');
      }
      const expiresAtMs = now + VIP_ID_DURATION_MS;
      tx.set(numberRef, { accountKey: key, expiresAtMs });
      tx.set(accountRef, { displayId, expiresAtMs });
      tx.update(grantRef, { usedExpiresAtMs: expiresAtMs });
      return { displayId, expiresAtMs };
    });
  }

  return { current, reserveFromVerifiedGrant };
}
