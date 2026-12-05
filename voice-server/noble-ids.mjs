import { readFileSync } from 'node:fs';

const ids = JSON.parse(readFileSync(new URL('./noble-ids.json', import.meta.url), 'utf8'));
if (ids.length !== 10 || new Set(ids).size !== 10 ||
    ids.some((id, digit) => id !== String(digit).repeat(7))) {
  throw new Error('The Noble catalogue must list the ten seven-digit repeats.');
}
const reserved = new Set(ids);
export const isNobleDisplayId = id => reserved.has(id);
