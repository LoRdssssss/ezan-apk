import { createRequire } from 'node:module';
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);
const gplayModule = await import('./node_modules/google-play-scraper/index.js');
const gplay = gplayModule.default;
const store = require('./node_modules/app-store-scraper/index.js');

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const REVIEWS_DIR = resolve(ROOT, 'research/data/reviews');
const OUT_JSON = resolve(ROOT, 'research/data/competitors.json');

export const APPS = [
  { id: 'ezanvaktipro', group: 'TR-1', depth: 'Derin', appId: 'com.mobilexsoft.ezanvakti', iosTerm: 'Ezan Vakti Pro', reviewCount: 3000 },
  { id: 'ediyanet', group: 'TR-1', depth: 'Derin', appId: 'tr.gov.diyanet.mobileapp.dib', iosTerm: 'e-Diyanet', reviewCount: 3000 },
  { id: 'diyanetbg', group: 'TR-1', depth: 'Orta', appId: 'com.ezanvaktiproapp', iosTerm: 'Diyanet Namaz Vakitleri', reviewCount: 500 },
  { id: 'namazvaktipro-ravza', group: 'TR-1', depth: 'Derin', appId: 'com.ravzasoft.yilliknamazvaktiturkiye', iosTerm: 'Namaz Vakti Pro', reviewCount: 1500 },
  { id: 'namazalarmkible', group: 'TR-1', depth: 'Derin', appId: 'com.simsekburak.android.namazvakitleri', iosTerm: 'Namaz Vakitleri Alarm Kıble', reviewCount: 3000 },
  { id: 'ayetonline', group: 'TR-1', depth: 'Orta', appId: 'com.glmtr.ayetonline', iosTerm: 'Ayet Online', reviewCount: 500 },
  { id: 'muslimpro', group: 'Global-2', depth: 'Derin', appId: 'com.bitsmedia.android.muslimpro', iosTerm: 'Muslim Pro', reviewCount: 3000 },
  { id: 'athan', group: 'Global-2', depth: 'Orta', appId: 'com.athan', iosTerm: 'Athan IslamicFinder', reviewCount: 1000 },
  { id: 'pillars', group: 'Global-2', depth: 'Derin', appId: 'com.pillars.pillars', iosTerm: 'Pillars Prayer Times', reviewCount: 1000 },
  { id: 'mawaqit', group: 'Global-2', depth: 'Orta', appId: 'com.kanout.mawaqit', iosTerm: 'MAWAQIT', reviewCount: 500 },
  { id: 'islamveihsan', group: 'TR-Reklamsız', depth: 'Orta', appId: 'com.erkammedya.namazvakti', iosTerm: 'Namaz Vakti islamveihsan', reviewCount: 500 },
  { id: 'vakitlerim', group: 'TR-Reklamsız', depth: 'Orta', appId: 'com.nevmara.vakitler', iosTerm: 'Namaz Vakitleri Nevmara', reviewCount: 500 },
  { id: 'ezan360', group: 'TR-Aday', depth: 'Orta', appId: 'com.ezanvakti.namazvakitleri', iosTerm: 'Ezan360', reviewCount: 1000 },
  { id: 'islamvakti', group: 'TR-Aday', depth: 'Orta', appId: 'com.alikesebi.islamvakti', iosTerm: 'İslam Vakti', reviewCount: 1000 },
  { id: 'ufukmarmara', group: 'TR-Aday', depth: 'Orta', appId: 'com.ufukmarmara.ezan', iosTerm: 'Ezan Alarmı', reviewCount: 1000 },
  { id: 'greentech', group: 'Kuran-1', depth: 'Derin', appId: 'com.greentech.quran', iosTerm: 'Al Quran Tafsir by Word', reviewCount: 1500 },
  { id: 'qurancom', group: 'Kuran-1', depth: 'Orta', appId: 'com.quran.labs.androidquran', iosTerm: 'Quran by Quran.com', reviewCount: 1000 },
  { id: 'hayrat', group: 'Kuran-1', depth: 'Derin', appId: 'com.hayteknoloji.hayrat.mkuran', iosTerm: 'Hayrat Kuran', reviewCount: 3000 },
  { id: 'hasenat', group: 'Kuran-1', depth: 'Orta', appId: 'net.hasenat.android.hatim', iosTerm: 'Hasenat Kuran', reviewCount: 1000 },
  { id: 'tarteel', group: 'Kuran-1', depth: 'Orta', appId: 'com.mmmoussa.iqra', iosTerm: 'Tarteel Quran', reviewCount: 1000 },
];

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function csvEscape(val) {
  const s = String(val ?? '').replace(/\r?\n/g, ' ').replace(/"/g, '""');
  return `"${s}"`;
}

async function fetchExodus(appId) {
  try {
    const res = await fetch(`https://reports.exodus-privacy.eu.org/en/reports/${appId}/latest/`, {
      redirect: 'follow',
      signal: AbortSignal.timeout(12000),
    });
    if (!res.ok) return { status: `HTTP_${res.status}`, trackers: null, permissions: null, url: `https://reports.exodus-privacy.eu.org/en/reports/search/${appId}/` };
    const html = await res.text();
    const trackerMatch = html.match(/(\d+)\s*trackers?/i);
    const permMatch = html.match(/(\d+)\s*permissions?/i);
    const trackerNames = [...html.matchAll(/class="[^"]*link[^"]*"[^>]*href="\/en\/trackers\/\d+\/"[^>]*>([^<]+)</g)]
      .map((m) => m[1].trim())
      .slice(0, 30);
    return {
      status: 'FOUND',
      url: res.url,
      trackers: trackerMatch ? Number(trackerMatch[1]) : null,
      permissions: permMatch ? Number(permMatch[1]) : null,
      trackerNames: [...new Set(trackerNames)],
    };
  } catch (e) {
    return { status: 'ERROR', error: e.message, trackers: null, permissions: null, url: `https://reports.exodus-privacy.eu.org/en/reports/search/${appId}/` };
  }
}

async function fetchIosMeta(term) {
  try {
    const res = await store.search({ term, country: 'tr', num: 1 });
    if (!res?.length) return null;
    const a = res[0];
    return { id: a.id, bundleId: a.appId, title: a.title, score: a.score, ratings: a.reviews, version: a.version, url: a.url };
  } catch {
    return null;
  }
}

async function main() {
  mkdirSync(REVIEWS_DIR, { recursive: true });
  const results = [];
  let totalReviews = 0;

  for (const item of APPS) {
    process.stdout.write(`Fetching ${item.id} (${item.appId})... `);
    const meta = await gplay.app({ appId: item.appId, lang: 'tr', country: 'tr' });
    let dataSafety = null;
    try {
      dataSafety = await gplay.datasafety({ appId: item.appId, lang: 'tr' });
    } catch {
      dataSafety = null;
    }
    const exodus = await fetchExodus(item.appId);
    const ios = await fetchIosMeta(item.iosTerm);

    // Fetch Turkish reviews
    let reviews = [];
    try {
      const revRes = await gplay.reviews({
        appId: item.appId,
        lang: 'tr',
        country: 'tr',
        sort: gplay.sort.NEWEST,
        num: item.reviewCount,
      });
      reviews = (revRes.data ?? revRes ?? []).map((r) => ({
        score: r.score,
        date: r.date ? new Date(r.date).toISOString().slice(0, 10) : '',
        version: r.version ?? '',
        text: r.text ?? '',
      }));
    } catch (e) {
      console.error(`reviews err ${item.appId}: ${e.message}`);
    }

    const csvLines = ['score,date,version,text', ...reviews.map((r) => [r.score, r.date, csvEscape(r.version), csvEscape(r.text)].join(','))];
    writeFileSync(resolve(REVIEWS_DIR, `${item.id}.csv`), csvLines.join('\n') + '\n', 'utf8');
    totalReviews += reviews.length;

    results.push({
      ...item,
      accessedAt: new Date().toISOString().slice(0, 10),
      play: {
        title: meta.title,
        developer: meta.developer,
        installs: meta.installs,
        minInstalls: meta.minInstalls,
        score: meta.score,
        ratings: meta.ratings,
        reviewsCount: meta.reviews,
        updated: meta.updated ? new Date(meta.updated).toISOString().slice(0, 10) : null,
        version: meta.version,
        adSupported: meta.adSupported,
        offersIAP: meta.offersIAP,
        free: meta.free,
        privacyPolicy: meta.privacyPolicy,
        url: meta.url,
        dataSafetySummary: dataSafety ? {
          sharedDataCount: dataSafety.sharedData?.length ?? 0,
          collectedDataCount: dataSafety.collectedData?.length ?? 0,
          sharedTypes: (dataSafety.sharedData ?? []).map((d) => d.type),
          collectedTypes: (dataSafety.collectedData ?? []).map((d) => d.type),
        } : null,
      },
      ios,
      exodus,
      scrapedReviewsCount: reviews.length,
    });
    console.log(`play=${meta.score?.toFixed(2)} (${meta.installs}) reviews=${reviews.length} exodus=${exodus.trackers ?? exodus.status}`);
    await sleep(300);
  }

  writeFileSync(OUT_JSON, JSON.stringify({ generatedAt: new Date().toISOString(), totalReviews, apps: results }, null, 2) + '\n', 'utf8');
  console.log(`DONE. Total scraped reviews: ${totalReviews}`);
}

main().catch((err) => { console.error(err); process.exitCode = 1; });
