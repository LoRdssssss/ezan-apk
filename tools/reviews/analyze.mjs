import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const COMP_PATH = resolve(ROOT, 'research/data/competitors.json');
const REVIEWS_DIR = resolve(ROOT, 'research/data/reviews');
const OUT_ANALYSIS = resolve(ROOT, 'research/data/review_analysis.json');

function parseCsv(content) {
  const lines = content.trim().split('\n');
  if (lines.length <= 1) return [];
  const rows = [];
  for (let i = 1; i < lines.length; i++) {
    const line = lines[i];
    const m = /^(\d+),([^,]*),"([^"]*(?:""[^"]*)*)","([^"]*(?:""[^"]*)*)"$/.exec(line);
    if (!m) continue;
    rows.push({
      score: Number(m[1]),
      date: m[2],
      version: m[3].replace(/""/g, '"'),
      text: m[4].replace(/""/g, '"'),
    });
  }
  return rows;
}

const COMPLAINT_RULES = [
  ['N', /(bildirim|ezan\s*(çal|cal|gel|okun|ses)|alarm|hatırlat|hatirlat|sabah\s*namaz|sessiz|çalmıyor|calmiyor|ötmüyor|otmuyor|uyarı|uyari|duyul|geç\s*gel|gec\s*gel|erteleme)/i],
  ['V', /(yanlış\s*vakit|yanlis\s*vakit|vakit\s*yanlış|vakit\s*yanlis|diyanet.*uyum|farklı\s*göster|dakika\s*fark|saat\s*yanlış|yanlış\s*göster|yanlis\s*goster|uyuşmuyor|uyusmuyor)/i],
  ['L', /(konum|şehir|sehir|ilçe|ilce|gps|otomatik\s*bul|yurt\s*dışı|yurtdışı|yurtdisi|yer\s*bul)/i],
  ['P', /(açılmıyor|acilmiyor|çök|cok|donuyor|kasıyor|kasiyor|yavaş|yavas|hata|bug|güncelleme\s*sonrası|çalışmıyor|calismiyor|pil\s*tüket|batarya|şarj|sarj|boyut|kaplıyor)/i],
  ['R', /(reklam|ad|uygunsuz|müstehcen|mustehcen|bahis|kumar|açılır\s*pencere|video\s*reklam|tam\s*ekran)/i],
  ['S', /(abonelik|ücret|ucret|para|fiyat|pahalı|pahali|iade|pro\s*sürüm|premium|kilitli|satın\s*al|kart|ödeme|odeme)/i],
  ['Q', /(kuran|kur'an|kur’an|ayet|sure|meal|hatim|sesli\s*dinle|okuyucu|hız\s*ayar|hiz\s*ayar|sayfa|tefsir|ileri\s*sar|geri\s*sar|araya\s*kaldı)/i],
  ['D', /(veri\s*kayb|silindi|sıfırlandı|sifirlandi|zikir.*gitti|hatim.*gitti|yedek|ayar.*gitti|kayboldu)/i],
  ['U', /(karmaşık|karmasik|karışık|karisik|küçük\s*yazı|kucuk\s*yazi|okunmuyor|yaşlı|yasli|bulamıyorum|bulamiyorum|kullanım\s*zor|arayüz|tema|karanlık)/i],
  ['G', /(gizlilik|izin|konum\s*izni|kişisel\s*veri|kisisel\s*veri|takip|izleme|güven)/i],
  ['C', /(spam|taciz|gereksiz\s*bildirim|sürekli\s*bildirim|zorla|dayat|kapatamıyorum|bildirim\s*gelip\s*duruyor)/i],
];

const PRAISE_RULES = [
  ['reklamsiz', /(reklamsız|reklamsiz|reklam\s*yok|reklam\s*olmaması)/i],
  ['sade_arayuz', /(sade|kullanışlı|kullanisli|kolay|anlaşılır|anlasilir|şık|sik|temiz|ferah|güzel\s*tasarım|arayüz)/i],
  ['ezan_sesi', /(ezan\s*sesi|müezzin|makam|ses\s*çok\s*güzel|sesi\s*harika|huzur)/i],
  ['bildirim_duzeni', /(tam\s*vaktinde|vaktinde\s*uyarı|bildirim.*harika|alarm.*güzel|kaçırmıyorum|kacirmiyorum)/i],
  ['widget', /(widget|ana\s*ekran|kilit\s*ekran|ekranda\s*gör|bildirim\s*çubuğ|ustte)/i],
  ['internetsiz', /(internetsiz|çevrimdışı|cevrimdisi|offline|internet\s*olmadan)/i],
  ['hadis_dua', /(hadis|dua|esma|ayet\s*gün|günün\s*ayeti|zikir|tesbih|zikirmatik)/i],
  ['kible', /(kıble|kible|pusula)/i],
  ['kuran_ses_meal', /(kuran|meal|tefsir|hatim|dinle|okuma|araba.*dinle|arka\s*plan)/i],
  ['diyanet_uyumu', /(diyanet|doğru\s*vakit|vakitler\s*doğru|birebir)/i],
];

function classifyComplaint(text) {
  const matched = [];
  for (const [code, regex] of COMPLAINT_RULES) {
    if (regex.test(text)) matched.push(code);
  }
  return matched.length ? matched : ['X'];
}

function classifyPraise(text) {
  const matched = [];
  for (const [code, regex] of PRAISE_RULES) {
    if (regex.test(text)) matched.push(code);
  }
  return matched;
}

const comp = JSON.parse(readFileSync(COMP_PATH, 'utf8'));
const now = new Date('2026-12-07T00:00:00Z');
const d90 = new Date(now.getTime() - 90 * 86400_000).toISOString().slice(0, 10);
const d365 = new Date(now.getTime() - 365 * 86400_000).toISOString().slice(0, 10);

const globalComplaints = {};
const globalComplaints90 = {};
const globalPraise = {};
let totalAnalyzed = 0;
let totalLow = 0;
let totalLow90 = 0;
let totalHigh = 0;

const perApp = [];

for (const app of comp.apps) {
  const rows = parseCsv(readFileSync(resolve(REVIEWS_DIR, `${app.id}.csv`), 'utf8'));
  const low = rows.filter((r) => r.score <= 3);
  const low90 = low.filter((r) => r.date >= d90);
  const low365 = low.filter((r) => r.date >= d365);
  const high = rows.filter((r) => r.score >= 4);

  const counts = {};
  const counts90 = {};
  const praise = {};

  for (const r of low) {
    for (const c of classifyComplaint(r.text)) {
      counts[c] = (counts[c] ?? 0) + 1;
      globalComplaints[c] = (globalComplaints[c] ?? 0) + 1;
    }
  }
  for (const r of low90) {
    for (const c of classifyComplaint(r.text)) {
      counts90[c] = (counts90[c] ?? 0) + 1;
      globalComplaints90[c] = (globalComplaints90[c] ?? 0) + 1;
    }
  }
  for (const r of high) {
    for (const p of classifyPraise(r.text)) {
      praise[p] = (praise[p] ?? 0) + 1;
      globalPraise[p] = (globalPraise[p] ?? 0) + 1;
    }
  }

  totalAnalyzed += rows.length;
  totalLow += low.length;
  totalLow90 += low90.length;
  totalHigh += high.length;

  perApp.push({
    id: app.id,
    title: app.play.title,
    group: app.group,
    depth: app.depth,
    totalReviews: rows.length,
    lowCount: low.length,
    low90Count: low90.length,
    low365Count: low365.length,
    highCount: high.length,
    complaintRatesPct: Object.fromEntries(
      Object.entries(counts).map(([k, v]) => [k, low.length ? Number(((v / low.length) * 100).toFixed(1)) : 0])
    ),
    complaintCounts: counts,
    complaintRates90Pct: Object.fromEntries(
      Object.entries(counts90).map(([k, v]) => [k, low90.length ? Number(((v / low90.length) * 100).toFixed(1)) : 0])
    ),
    praiseCounts: praise,
  });
}

const summary = {
  generatedAt: new Date().toISOString(),
  totalAnalyzed,
  totalLow,
  totalLow90,
  totalHigh,
  globalComplaintRatesPct: Object.fromEntries(
    Object.entries(globalComplaints)
      .sort((a, b) => b[1] - a[1])
      .map(([k, v]) => [k, { count: v, pctOfLow: Number(((v / totalLow) * 100).toFixed(1)) }])
  ),
  globalComplaint90RatesPct: Object.fromEntries(
    Object.entries(globalComplaints90)
      .sort((a, b) => b[1] - a[1])
      .map(([k, v]) => [k, { count: v, pctOfLow90: totalLow90 ? Number(((v / totalLow90) * 100).toFixed(1)) : 0 }])
  ),
  globalPraiseCounts: Object.fromEntries(
    Object.entries(globalPraise).sort((a, b) => b[1] - a[1])
  ),
  perApp,
};

writeFileSync(OUT_ANALYSIS, JSON.stringify(summary, null, 2) + '\n', 'utf8');
console.log('Analyzed:', totalAnalyzed, 'Low (1-3*):', totalLow, 'High (4-5*):', totalHigh);
console.log('Global Complaints:', summary.globalComplaintRatesPct);
console.log('Global Praise:', summary.globalPraiseCounts);
