import { createHash } from 'node:crypto';
import { mkdir, writeFile } from 'node:fs/promises';

const revision = '8c895c31df9d3a92a978175e2945fbfb343ce4d6';
const expected = 'be01b5f6350e1f1b87470b87f41cb88f9a4cb3c6a8dfbddcc1b9e8c53bf5ba82';
const url = `https://raw.githubusercontent.com/ZEGOCLOUD/zego_server_assistant/${revision}/token/nodejs/server/zegoServerAssistant.js`;
const response = await fetch(url, { redirect: 'error', signal: AbortSignal.timeout(15_000) });
if (!response.ok) throw new Error('Could not fetch the pinned ZEGOCLOUD server SDK.');
const bytes = Buffer.from(await response.arrayBuffer());
if (createHash('sha256').update(bytes).digest('hex') !== expected) {
  throw new Error('The downloaded ZEGOCLOUD SDK does not match the pinned checksum.');
}
const directory = new URL('../vendor/', import.meta.url);
await mkdir(directory, { recursive: true });
// Keep the provider's wire format unchanged while suppressing debug
// disclosures and refreshing its randomness using Node's CSPRNG.
let source = bytes.toString('utf8');
const patches = [
  ["    console.log('plain text: ', plaintText);", ""],
  ["    console.log('iv', iv);", ""],
  ["return Math.ceil((a + (b - a)) * Math.random());", "return crypto_1.randomInt(a, b + 1);"],
  ["Math.floor(Math.random() * str.length)", "crypto_1.randomInt(str.length)"],
];
for (const [from, to] of patches) {
  if (source.split(from).length !== 2) throw new Error('Pinned SDK patch no longer matches.');
  source = source.replace(from, to);
}
await writeFile(new URL('zegoServerAssistant.cjs', directory), source);
console.log('Pinned ZEGOCLOUD server SDK verified; debug logging removed.');
