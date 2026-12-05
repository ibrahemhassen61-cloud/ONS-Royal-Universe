import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { makeHttpApi, providerUserId } from '../api.mjs';
import { buildVoiceIssuer, TOKEN_TTL_SECONDS } from '../issuer.mjs';

const owner = 'test_owner_bearer_payload';
const guest = 'test_guest_bearer_payload';
const roomId = 'ons_0102030405060708';

async function fixture(t, { consumeQuota = async () => true, active = true } = {}) {
  const rooms = new Map();
  const issued = [];
  const api = makeHttpApi({
    verifyIdentity: async token => {
      if (token === owner) return { uid: 'test-owner' };
      if (token === guest) return { uid: 'test-guest' };
      throw new Error('invalid bearer');
    },
    rooms: {
      async create(room) {
        if (rooms.has(room.id)) return false;
        rooms.set(room.id, { ...room, active });
        return true;
      },
      async get(id) { return rooms.get(id); },
    },
    async issueToken(access) {
      issued.push(access);
      return { appId: 42, token: 'test-not-a-real-provider-token', expiresInSeconds: 900 };
    },
    consumeQuota,
    allocateAccountId: async uid => uid === 'test-owner' ? '1' : '1500000',
    currentVipId: async uid => uid === 'test-guest'
        ? { displayId: '1234567', expiresAtMs: 2_700_000_000 }
        : null,
    randomRoomId: () => roomId,
  });
  const server = createServer(api);
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => new Promise(resolve => server.close(resolve)));
  const origin = `http://127.0.0.1:${server.address().port}`;
  async function post(path, token, body = {}) {
    const headers = { 'Content-Type': 'application/json' };
    if (token) headers.Authorization = `Bearer ${token}`;
    const r = await fetch(origin + path, { method: 'POST', headers, body: JSON.stringify(body) });
    return { status: r.status, body: await r.json(), cache: r.headers.get('cache-control') };
  }
  return { post, issued };
}

test('authenticated creation and join share an ID; only the verified owner is host', async t => {
  const { post, issued } = await fixture(t);
  const created = await post('/v1/rooms', owner, { name: '  المجلس الملكي  ' });
  assert.deepEqual(created, { status: 201, body: { id: roomId, name: 'المجلس الملكي' }, cache: 'no-store' });
  for (const [bearer, uid, role] of [[owner, 'test-owner', 'host'], [guest, 'test-guest', 'audience']]) {
    const grant = await post(`/v1/rooms/${roomId}/join`, bearer);
    assert.equal(grant.status, 200);
    assert.equal(grant.cache, 'no-store');
    assert.equal(grant.body.roomId, roomId);
    assert.equal(grant.body.role, role);
    assert.equal(grant.body.userId, providerUserId(uid));
    assert.equal('ownerUid' in grant.body, false);
  }
  assert.equal(issued.length, 2);
  assert.notEqual(issued[0].userId, issued[1].userId);
});

test('missing or invalid authentication cannot create or join a room', async t => {
  const { post, issued } = await fixture(t);
  for (const token of [null, 'invalid_unknown_token_example']) {
    assert.equal((await post('/v1/rooms', token, {name: 'Test'})).status, 401);
    assert.equal((await post(`/v1/rooms/${roomId}/join`, token)).status, 401);
  }
  assert.equal(issued.length, 0);
});

test('client cannot submit owner, role or publisher flags', async t => {
  const { post, issued } = await fixture(t);
  assert.equal((await post('/v1/rooms', owner, { name: 'Test', ownerUid: 'test-guest' })).status, 400);
  await post('/v1/rooms', owner, { name: 'Test' });
  for (const payload of [{role: 'host'}, { canPublish: true }, {uid: 'test-owner'}]) {
    assert.equal((await post(`/v1/rooms/${roomId}/join`, guest, payload)).status, 400);
  }
  assert.equal(issued.length, 0);
});

test('unknown, closed or legacy local-only room IDs never produce a token', async t => {
  const { post, issued } = await fixture(t, { active: false });
  await post('/v1/rooms', owner, { name: 'Test' });
  for (const id of [roomId, 'ons_deadbeef', 'ons_1111111111111111']) {
    assert.equal((await post(`/v1/rooms/${id}/join`, guest)).status, 404);
  }
  assert.equal(issued.length, 0);
});

test('oversized and over-quota calls are rejected', async t => {
  const { post, issued } = await fixture(t, { consumeQuota: async (_, action) => action === 'create' });
  assert.equal((await post('/v1/rooms', owner, { name: 'X'.repeat(9000) })).status, 413);
  await post('/v1/rooms', owner, { name: 'Test' });
  assert.equal((await post(`/v1/rooms/${roomId}/join`, guest)).status, 429);
  assert.equal(issued.length, 0);
});

test('provider token stays bound to one verified identity, room and role', () => {
  const recorded = [];
  const issue = buildVoiceIssuer({ appId: 42, serverSecret: 'z'.repeat(32),
    generateToken04: (appId, userId, _secret, ttl, payload) => {
      recorded.push({ appId, userId, ttl, payload: JSON.parse(payload) });
      return '04' + 'a'.repeat(32);
    },
  });
  const userId = providerUserId('test-user');
  for (const [role, publish] of [['host', 1], ['audience', 0]]) {
    const result = issue({ roomId, userId, role });
    assert.equal(result.expiresInSeconds, TOKEN_TTL_SECONDS);
    const entry = recorded.at(-1);
    assert.equal(entry.userId, userId);
    assert.equal(entry.payload.room_id, roomId);
    assert.equal(entry.payload.privilege[1], 1);
    assert.equal(entry.payload.privilege[2], publish);
  }
});

test('profile returns the caller base and effective ID with no public write path', async t => {
  const { post } = await fixture(t);
  assert.equal((await post('/v1/profile', null)).status, 401);
  for (const fields of [{ pool: 'admin' }, { displayId: '1' }, { uid: 'test-owner' }]) {
    assert.equal((await post('/v1/profile', guest, fields)).status, 400);
  }
  assert.deepEqual((await post('/v1/profile', guest)).body, {
    baseDisplayId: '1500000',
    displayId: '1234567',
    vipExpiresAtMs: 2_700_000_000,
  });
  assert.deepEqual((await post('/v1/profile', owner)).body, {
    baseDisplayId: '1', displayId: '1', vipExpiresAtMs: null,
  });
  assert.equal((await post('/v1/vip-ids/claim', guest, {displayId: '1111111'})).status, 404);
});
