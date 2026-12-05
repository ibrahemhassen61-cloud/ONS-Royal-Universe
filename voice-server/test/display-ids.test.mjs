import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { makeAccountIdRegistry } from '../account-ids.mjs';
import { isNobleDisplayId } from '../noble-ids.mjs';
import { makeVipIdRegistry, VIP_ID_DURATION_MS } from '../vip-ids.mjs';

function fixture() {
  const data = new Map();
  let tail = Promise.resolve();
  return {
    data,
    collection: name => ({ doc: key => `${name}/${key}` }),
    runTransaction(run) {
      const result = tail.then(async () => {
        const edits = new Map();
        const tx = {
          get: async ref => ({ data: () => data.get(ref) }),
          set: (ref, item) => edits.set(ref, { ...item }),
          create(ref, item) {
            if (data.has(ref)) throw new Error('existing record');
            edits.set(ref, { ...item });
          },
          update: (ref, item) => edits.set(ref, { ...data.get(ref), ...item }),
        };
        const returned = await run(tx);
        for (const [key, value] of edits) data.set(key, value);
        return returned;
      });
      tail = result.catch(() => {});
      return result;
    },
  };
}

test('normal IDs begin at 1500000, admin display IDs at 1, and IDs are stable', async () => {
  const allocate = makeAccountIdRegistry(fixture());
  assert.deepEqual(await Promise.all([
    allocate('user-a'), allocate('user-b'), allocate('user-a'),
    allocate('admin-a', 'admin'), allocate('admin-b', 'admin'), allocate('admin-a'),
  ]), ['1500000', '1500001', '1500000', '1', '2', '1']);
  await assert.rejects(allocate('user-a', 'admin'), /immutable public/);
  assert.equal(await allocate('user-a'), '1500000');
});

test('number pools will not wrap into another range', async () => {
  const db = fixture();
  const allocate = makeAccountIdRegistry(db);
  db.data.set('onsDisplayIdCounters/public', { nextId: 9_999_998 });
  db.data.set('onsDisplayIdCounters/admin', { nextId: 154 });
  assert.equal(await allocate('last-member'), '9999998');
  assert.equal(await allocate('last-staff', 'admin'), '154');
  await assert.rejects(allocate('next-member'), /exhausted/);
  await assert.rejects(allocate('next-staff', 'admin'), /exhausted/);
});

test('VIP catalogue has exactly 100 distinct seven-digit numbers outside the normal and staff pools', () => {
  const data = JSON.parse(readFileSync(new URL('../vip-ids.json', import.meta.url), 'utf8'));
  const ids = data.flatMap(group => group.ids);
  assert.equal(ids.length, 100);
  assert.equal(new Set(ids).size, 100);
  for (const id of ids) {
    assert.match(id, /^1[0-4][0-9]{5}$/);
    assert.equal(isNobleDisplayId(id), false);
  }
});

test('VIP leases require a verified grant, block duplicate assignment, and return to the pool after 30 days', async () => {
  const db = fixture();
  let now = 2_000_000;
  const vip = makeVipIdRegistry(db, () => now);
  const firstUid = 'first-user';
  const secondUid = 'second-user';
  const number = '1234567';
  const first = 'fixture_grant_one';
  const second = 'fixture_grant_two';
  const addGrant = (uid, receipt) => db.data.set('onsVerifiedVipIdGrants/' + receipt, {
    verified: true,
    type: 'vip_display_id',
    accountKey: createHash('sha256').update(uid).digest('hex'),
    displayId: number,
  });
  await assert.rejects(vip.reserveFromVerifiedGrant(firstUid, number, first), /verified/);
  addGrant(firstUid, first);
  addGrant(secondUid, second);
  await assert.rejects(vip.reserveFromVerifiedGrant(secondUid, number, first), /verified/);
  const assigned = await vip.reserveFromVerifiedGrant(firstUid, number, first);
  assert.equal(assigned.expiresAtMs, now + VIP_ID_DURATION_MS);
  assert.deepEqual(await vip.current(firstUid), assigned);
  await assert.rejects(vip.reserveFromVerifiedGrant(secondUid, number, second), /active/);
  now = assigned.expiresAtMs;
  assert.equal(await vip.current(firstUid), null);
  assert.deepEqual(await vip.reserveFromVerifiedGrant(firstUid, number, first), assigned);
  assert.equal(await vip.current(firstUid), null);
  const reissued = await vip.reserveFromVerifiedGrant(secondUid, number, second);
  assert.equal(reissued.expiresAtMs, now + VIP_ID_DURATION_MS);
  assert.deepEqual(await vip.current(secondUid), reissued);
});

test('Noble reserves all ten repeated IDs and normal allocation skips them', async () => {
  const expected = Array.from({ length: 10 }, (_, i) => String(i).repeat(7));
  const catalogue = JSON.parse(readFileSync(new URL('../noble-ids.json', import.meta.url)));
  assert.deepEqual(catalogue, expected);
  const db = fixture();
  const allocate = makeAccountIdRegistry(db);
  db.data.set('onsDisplayIdCounters/public', { nextId: 2_222_221 });
  assert.equal(await allocate('before-noble'), '2222221');
  assert.equal(await allocate('after-noble'), '2222223');
  assert.equal(await allocate('admin', 'admin'), '1');
});
