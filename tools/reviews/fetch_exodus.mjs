import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const COMP_PATH = resolve(ROOT, 'research/data/competitors.json');

const data = JSON.parse(readFileSync(COMP_PATH, 'utf8'));
for (const app of data.apps) {
  try {
    const res = await fetch(`https://reports.exodus-privacy.eu.org/en/reports/${app.appId}/latest/`, {
      redirect: 'follow',
      signal: AbortSignal.timeout(12000),
    });
    if (!res.ok) {
      app.exodus = {
        status: `HTTP_${res.status}`,
        trackers: null,
        permissions: null,
        trackerNames: [],
        url: `https://reports.exodus-privacy.eu.org/en/reports/search/${app.appId}/`,
      };
      console.log(app.id.padEnd(22), app.exodus.status);
      continue;
    }
    const html = await res.text();
    const badges = [...html.matchAll(/<span class="badge badge-pill [^"]*reports">(\d+)<\/span>/g)].map((m) => Number(m[1]));
    const trackerNames = [...new Set([...html.matchAll(/href="\/en\/trackers\/\d+\/">([^<]+)<\/a>/g)].map((m) => m[1].trim()))];
    const verMatch = html.match(/Version\s+([0-9A-Za-z._-]+)/i);
    app.exodus = {
      status: 'FOUND',
      url: res.url,
      version: verMatch ? verMatch[1] : null,
      trackers: badges[0] ?? trackerNames.length,
      permissions: badges[1] ?? null,
      trackerNames,
    };
  } catch (e) {
    app.exodus = {
      status: 'ERROR',
      error: e.message,
      trackers: null,
      permissions: null,
      trackerNames: [],
      url: `https://reports.exodus-privacy.eu.org/en/reports/search/${app.appId}/`,
    };
  }
  console.log(app.id.padEnd(22), app.exodus.status, `trackers=${app.exodus.trackers}`, `perms=${app.exodus.permissions}`, app.exodus.trackerNames.slice(0, 4).join(', '));
}
writeFileSync(COMP_PATH, JSON.stringify(data, null, 2) + '\n', 'utf8');
