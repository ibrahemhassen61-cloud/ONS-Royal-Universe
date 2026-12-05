import { access } from 'node:fs/promises';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { buildVoiceIssuer } from '../issuer.mjs';

const source = new URL('../vendor/zegoServerAssistant.cjs', import.meta.url);
const installed = await access(source).then(() => true, () => false);

test('pinned provider emits fresh fixture tokens without logging invitations', {
  skip: installed ? false : 'Run npm run install:zego to exercise the pinned SDK.',
}, async () => {
  const { default: sdk } = await import(source);
  const issue = buildVoiceIssuer({
    appId: 42,
    serverSecret: 'z'.repeat(32), // Local fixture, not a real service key.
    generateToken04: sdk.generateToken04,
  });
  const audit = [];
  const realLog = console.log;
  console.log = (...fields) => audit.push(fields);
  try {
    const request = {
      roomId: 'ons_0102030405060708',
      userId: 'ons_PUBLIC_TEST_FIXTURE',
      role: 'audience',
    };
    const first = issue(request);
    const second = issue(request);
    assert.match(first.token, /^04[A-Za-z0-9+/]+=*$/);
    assert.notEqual(first.token, second.token);
    assert.equal(audit.length, 0);
  } finally {
    console.log = realLog;
  }
});
