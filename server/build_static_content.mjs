import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const CONTENT_DIR = resolve(ROOT, 'content');
const DIST_DIR = resolve(ROOT, 'server/dist');

function sha256(buf) {
  return createHash('sha256').update(buf).digest('hex');
}

const files = ['cities_tr.json', 'zikirler.json', 'dini_gunler.json', 'hadis_dua_pool.json'];
mkdirSync(DIST_DIR, { recursive: true });

const assets = {};
for (const name of files) {
  const raw = readFileSync(resolve(CONTENT_DIR, name));
  const parsed = JSON.parse(raw.toString('utf8'));
  if (parsed.schemaVersion !== 1) throw new Error(`Invalid schemaVersion in ${name}`);
  if (name === 'cities_tr.json' && parsed.cities.filter((c) => c.country === 'TR').length !== 81) {
    throw new Error('Expected all 81 Turkish provinces in cities_tr.json');
  }
  assets[name] = {
    sha256: sha256(raw),
    bytes: raw.length,
  };
  writeFileSync(resolve(DIST_DIR, name), raw);
}

const manifest = {
  schemaVersion: 1,
  generatedAt: '2026-12-07T00:00:00Z',
  assets,
};

writeFileSync(resolve(DIST_DIR, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n', 'utf8');
console.log('Built static content manifest:', Object.keys(assets).join(', '));
