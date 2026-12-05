export const TOKEN_TTL_SECONDS = 15 * 60;

export function buildVoiceIssuer({ appId, serverSecret, generateToken04 }) {
  if (!Number.isSafeInteger(appId) || appId <= 0 || appId > 0xffffffff ||
      typeof serverSecret !== 'string' ||
      Buffer.byteLength(serverSecret, 'utf8') !== 32 ||
      !/^[\x20-\x7e]{32}$/.test(serverSecret) ||
      typeof generateToken04 !== 'function') {
    throw new Error('Set a valid ZEGOCLOUD App ID and Server Secret on the server.');
  }
  return ({ roomId, userId, role }) => {
    const payload = {
      room_id: roomId,
      privilege: { 1: 1, 2: role === 'host' ? 1 : 0 },
      stream_id_list: null,
    };
    const token = generateToken04(appId, userId, serverSecret, TOKEN_TTL_SECONDS,
      JSON.stringify(payload));
    if (typeof token !== 'string' || !token.startsWith('04') || token.length < 32) {
      throw new Error('The provider did not return a valid Token04.');
    }
    return { appId, token, expiresInSeconds: TOKEN_TTL_SECONDS };
  };
}
