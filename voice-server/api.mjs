import { createHash, randomBytes } from 'node:crypto';

const ROOM = /^ons_[a-f0-9]{16}$/;
const USER_TOKEN = /^Bearer ([\w.-]{20,8192})$/;
const MAX_BODY = 4096;

class HttpError extends Error {
  constructor(status, code) {
    super(code);
    this.status = status;
    this.code = code;
  }
}

function reply(res, status, payload) {
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
  });
  res.end(JSON.stringify(payload));
}

async function readJson(req) {
  if (!/^application\/json(?:\s*;|$)/i.test(req.headers['content-type'] || '')) {
    throw new HttpError(415, 'json_required');
  }
  const declared = Number(req.headers['content-length']);
  if (declared > MAX_BODY) throw new HttpError(413, 'body_too_large');
  let size = 0;
  const chunks = [];
  // Preserve the connection long enough to send an HTTP 413 on chunked bodies.
  for await (const chunk of req.iterator({ destroyOnReturn: false })) {
    size += chunk.length;
    if (size > MAX_BODY) {
      req.resume();
      throw new HttpError(413, 'body_too_large');
    }
    chunks.push(chunk);
  }
  try {
    const result = JSON.parse(Buffer.concat(chunks).toString('utf8'));
    if (!result || Array.isArray(result) || typeof result !== 'object') {
      throw new Error('expected object');
    }
    return result;
  } catch {
    throw new HttpError(400, 'invalid_json');
  }
}

export function cleanRoomName(value) {
  if (typeof value !== 'string') return null;
  const name = value.trim().normalize('NFC');
  if (!name || [...name].length > 35 || /[\p{Cc}\p{Cf}]/u.test(name)) return null;
  return name;
}

export function providerUserId(uid) {
  return 'ons_' + createHash('sha256').update(uid).digest('hex').slice(0, 32);
}

export function makeHttpApi({ verifyIdentity, rooms, issueToken, consumeQuota, allocateAccountId, currentVipId,
  randomRoomId = () => 'ons_' + randomBytes(8).toString('hex'),
  onError = () => {}, }) {
  return async (req, res) => {
    try {
      const path = (req.url || '').split('?')[0];
      if (req.method === 'GET' && path === '/healthz') {
        return reply(res, 200, { ok: true });
      }
      const join = /^\/v1\/rooms\/([^/]+)\/join$/.exec(path);
      if (req.method !== 'POST' ||
          (path !== '/v1/rooms' && path !== '/v1/profile' && !join)) {
        throw new HttpError(404, 'not_found');
      }
      const match = USER_TOKEN.exec(req.headers.authorization || '');
      if (!match) throw new HttpError(401, 'authentication_required');
      let identity;
      try {
        identity = await verifyIdentity(match[1]);
      } catch {
        throw new HttpError(401, 'authentication_required');
      }
      const uid = identity?.uid;
      if (typeof uid !== 'string' || !uid || uid.length > 128) {
        throw new HttpError(401, 'authentication_required');
      }

      if (path === '/v1/profile') {
        const body = await readJson(req);
        if (Object.keys(body).length) throw new HttpError(400, 'invalid_profile_request');
        if (!await consumeQuota(uid, 'profile')) throw new HttpError(429, 'rate_limited');
        // No client-supplied display number, ID pool, account or permissions.
        const baseDisplayId = await allocateAccountId(uid);
        const vip = currentVipId ? await currentVipId(uid) : null;
        return reply(res, 200, {
          displayId: vip?.displayId ?? baseDisplayId,
          baseDisplayId,
          vipExpiresAtMs: vip?.expiresAtMs ?? null,
        });
      }

      if (path === '/v1/rooms') {
        const body = await readJson(req);
        const name = cleanRoomName(body.name);
        if (name === null || Object.keys(body).some(key => key !== 'name')) {
          throw new HttpError(400, 'invalid_room_name');
        }
        if (!await consumeQuota(uid, 'create')) throw new HttpError(429, 'rate_limited');
        for (let attempt = 0; attempt < 4; attempt++) {
          const id = randomRoomId();
          if (!ROOM.test(id)) throw new Error('Room ID generation failed.');
          const room = { id, name, ownerUid: uid, active: true };
          if (await rooms.create(room)) return reply(res, 201, { id, name });
        }
        throw new Error('Room creation did not allocate a unique code.');
      }

      const roomId = join[1];
      if (!ROOM.test(roomId)) throw new HttpError(404, 'room_unavailable');
      const body = await readJson(req);
      if (Object.keys(body).length) throw new HttpError(400, 'invalid_join_request');
      if (!await consumeQuota(uid, 'join')) throw new HttpError(429, 'rate_limited');
      const room = await rooms.get(roomId);
      if (!room?.active) throw new HttpError(404, 'room_unavailable');
      const role = room.ownerUid === uid ? 'host' : 'audience';
      const userId = providerUserId(uid);
      const grant = await issueToken({ roomId, userId, role });
      return reply(res, 200, { ...grant, roomId, name: room.name, userId, role });
    } catch (error) {
      if (error instanceof HttpError) {
        return reply(res, error.status, { error: error.code });
      }
      onError(); // Never include raw auth, payload, or upstream error details.
      return reply(res, 503, { error: 'voice_service_unavailable' });
    }
  };
}
