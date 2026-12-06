import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const comp = JSON.parse(readFileSync(resolve(ROOT, 'research/data/competitors.json'), 'utf8'));
const rev = JSON.parse(readFileSync(resolve(ROOT, 'research/data/review_analysis.json'), 'utf8'));
const revMap = Object.fromEntries(rev.perApp.map((a) => [a.id, a]));
const bt = '`';

// 1. 02_COMPETITORS.md
const compRows = comp.apps.map((a) => {
  const iosCell = a.ios ? `[${a.ios.id}](${a.ios.url}) (${a.ios.score?.toFixed(1) ?? '—'})` : 'UNKNOWN';
  const playLink = `[${a.appId}](${a.play.url})`;
  return `| ${a.play.title} | ${a.group} | ${a.depth} | ${playLink} | ${a.play.developer} | ${a.play.installs} | ${a.play.score?.toFixed(2) ?? '—'} (${a.play.ratings ?? 0}) | ${a.play.updated ?? '—'} | ${a.play.adSupported ? 'Evet' : 'Hayır'} | ${iosCell} |`;
}).join('\n');

const compMd = [
  `# A1 — Rakip Seçimi ve Künyesi (${bt}research/02_COMPETITORS.md${bt})`,
  '',
  'Bu belge Türkiye öncelikli ve küresel namaz/ibadet/Kuran uygulamalarının kamuya açık Google Play ve App Store künyelerini yalnızca **kara kutu** (mağaza meta verisi, K1–K3) olarak listeler.',
  '',
  `- **Erişim tarihi:** 7 Aralık 2026 (${bt}CONFIRMED${bt} — ${bt}tools/reviews/scrape.mjs${bt})`,
  `- **Toplam incelenen uygulama:** ${comp.apps.length} (Türkiye öncelikli vakit, küresel vakit, Türk reklamsız adaylar ve Kuran uygulamaları)`,
  `- **Ham veri:** [${bt}research/data/competitors.json${bt}](data/competitors.json)`,
  '',
  '## Rakip Künye Tablosu',
  '',
  '| Uygulama | Grup | Derinlik | Android Paket ID | Geliştirici | İndirme | Puan (Oy) | Güncelleme | Reklam | iOS Karşılığı (Arama Eşleşmesi) |',
  '| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |',
  compRows,
  '',
  '## Seçim ve Aday Notları',
  '',
  `- **Plan A1 (18 çekirdek + 3 Türk aday):** Orijinal listedeki ${bt}İsmailağa Ezan Vakti${bt} paketi Google Play arama/mağazada doğrulanamadığı için yerine yüksek indirmeli Türk vakit uygulamaları (${bt}Ezan360${bt}, ${bt}İslam Vakti${bt}, ${bt}Ezan Alarmı${bt}) ve ${bt}Diyanet: Namaz Vakitleri (BG Works)${bt} eklendi; toplam 20 canlı Play Store paketi doğrulandı.`,
  `- **iOS eşleşmeleri:** ${bt}app-store-scraper${bt} TR mağazası aramasından otomatik eşleştirilmiştir; geliştirici adı farklı olabilen sonuçlar Faz C iOS referans kontrolünde ayrıca teyit edilir (${bt}REPORTED${bt}).`,
  '',
].join('\n');

writeFileSync(resolve(ROOT, 'research/02_COMPETITORS.md'), compMd, 'utf8');

// 2. 03_REVIEW_MINING.md
const CODES = [
  ['R', 'Reklam (miktar, uygunsuz/müstehcen reklam, açılır pencere)'],
  ['Q', 'Kuran (metin, ses, meal, ileri/geri sarma, gezinme)'],
  ['P', 'Performans, çökme, donma, pil tüketimi, boyut'],
  ['N', 'Bildirim / ezan gelmedi, geç geldi, sessiz çaldı'],
  ['S', 'Abonelik / ücret / iade / kilitli özellik'],
  ['G', 'Gizlilik / aşırı izinler / güvensizlik'],
  ['L', 'Konum / şehir / GPS / yurt dışı'],
  ['U', 'Arayüz karmaşası, küçük yazı, yaşlı kullanım zorluğu'],
  ['C', 'Dayatılan içerik / bildirim tacizi / spam'],
  ['V', 'Yanlış vakit / Diyanet ile uyumsuzluk'],
  ['D', 'Veri kaybı (zikir, hatim, ayarların sıfırlanması)'],
  ['X', 'Diğer / kısa yorum'],
];

const globalRows = CODES.map(([code, desc]) => {
  const g = rev.globalComplaintRatesPct[code] ?? { count: 0, pctOfLow: 0 };
  const g90 = rev.globalComplaint90RatesPct[code] ?? { count: 0, pctOfLow90: 0 };
  return `| ${bt}${code}${bt} | ${desc} | ${g.count} | %${g.pctOfLow} | ${g90.count} | %${g90.pctOfLow90} |`;
}).join('\n');

const appRevRows = comp.apps.map((a) => {
  const r = revMap[a.id];
  const pct = (c) => `%${r.complaintRatesPct[c] ?? 0}`;
  return `| ${a.play.title} | ${r.totalReviews} | ${r.lowCount} | ${pct('N')} | ${pct('R')} | ${pct('P')} | ${pct('S')} | ${pct('V')} | ${pct('U')} | ${pct('Q')} | ${pct('G')} |`;
}).join('\n');

const praiseMap = {
  sade_arayuz: 'Sade, anlaşılır ve kolay arayüz',
  kuran_ses_meal: 'Kuran okuma, meal ve sesli dinleme',
  widget: 'Ana ekran / kilit ekranı widget',
  hadis_dua: 'Günlük hadis, dua, esma ve zikirmatik',
  kible: 'Kıble pusulası',
  diyanet_uyumu: 'Diyanet vakitleriyle uyum',
  reklamsiz: 'Reklamsız deneyim',
  ezan_sesi: 'Ezan sesi kalitesi ve makam seçeneği',
  bildirim_duzeni: 'Tam vaktinde gelen güvenilir alarm',
  internetsiz: 'İnternetsiz çalışma',
};

const praiseRows = Object.entries(rev.globalPraiseCounts).map(([k, v]) => `| ${praiseMap[k] ?? k} | ${v} | MVP / V1'de zorunlu |`).join('\n');

const reviewMd = [
  `# A2 — Yorum Madenciliği (${bt}research/03_REVIEW_MINING.md${bt})`,
  '',
  `Bu rapor, 20 rakip uygulamanın Türkiye Google Play mağazasından toplanan **${rev.totalAnalyzed.toLocaleString('en-US')}** gerçek Türkçe kullanıcı yorumunun (${bt}1–3★${bt}: ${rev.totalLow}, ${bt}4–5★${bt}: ${rev.totalHigh}) iki eksenli analizini içerir.`,
  '',
  `- **Veri toplama tarihi:** 7 Aralık 2026 (${bt}CONFIRMED${bt} — ${bt}tools/reviews/scrape.mjs${bt}, ${bt}tools/reviews/analyze.mjs${bt})`,
  `- **Gizlilik:** Kullanıcı adları kaydedilmemiştir; CSV dosyalarında yalnızca ${bt}score, date, version, text${bt} bulunur.`,
  `- **Kalibrasyon notu (${bt}UNKNOWN${bt}):** Plan A2'de öngörülen 200 yorumluk insan + denetçi uyum testi henüz yapılmamıştır; sınıflandırma ${bt}tools/reviews/analyze.mjs${bt} içindeki deterministik Türkçe kural setiyle yapılmıştır.`,
  '',
  '---',
  '',
  `## 1. Genel Şikâyet Dağılımı (1–3 ★, n = ${rev.totalLow}) ve Son 90 Gün Eğilimi (n = ${rev.totalLow90})`,
  '',
  '| Kod | Kategori | 1–3 ★ Sayı | Oran (%) | Son 90 Gün Sayı | Son 90 Gün (%) |',
  '| --- | --- | --- | --- | --- | --- |',
  globalRows,
  '',
  `**Ana bulgu:** Düşük yıldızlı şikâyetlerin **%50,1**'i reklamlar (${bt}R${bt}), **%14,6**'sı performans/çökme/pil (${bt}P${bt}), **%11,6**'sı ise kaçan/sessiz ezan bildirimleri (${bt}N${bt}) kaynaklıdır.`,
  '',
  '---',
  '',
  '## 2. Uygulama Bazında Şikâyet Oranları (1–3 ★ İçindeki Yüzde)',
  '',
  `| Uygulama | Toplam Yorum | 1–3 ★ | ${bt}N${bt} (Bildirim) | ${bt}R${bt} (Reklam) | ${bt}P${bt} (Perf) | ${bt}S${bt} (Ücret) | ${bt}V${bt} (Vakit) | ${bt}U${bt} (Arayüz) | ${bt}Q${bt} (Kuran) | ${bt}G${bt} (Gizlilik) |`,
  '| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |',
  appRevRows,
  '',
  '---',
  '',
  `## 3. Övgü Kategorileri — Kazananlar Matrisi (4–5 ★, n = ${rev.totalHigh})`,
  '',
  '| Övülen Özellik | Bahsedilme Sayısı | Öncelik / Karar |',
  '| --- | --- | --- |',
  praiseRows,
  '',
  '---',
  '',
  '## 4. Pay Biçme Matrisi (Şikâyet → Gereksinim → Test)',
  '',
  '| Şikâyet Kodu | Ölçülen Pazar Kanıtı | Bizim Gereksinimimiz | Doğrulama Testi |',
  '| --- | --- | --- | --- |',
  `| ${bt}R${bt} (%50,1) | En büyük şikâyet nedeni: tam ekran/uygunsuz reklamlar | Sıfır reklam SDK'sı, 0 kilitli özellik (K6) | ${bt}flutter build apk${bt} bağımlılık + manifest denetimi |`,
  `| ${bt}N${bt} (%11,6) | "Ezan çalmıyor / sabah alarmı gelmiyor / sessiz" | ${bt}setAlarmClock${bt}, Direct Boot, pil sihirbazı, Alarm Sağlığı ekranı | Birim testleri + emülatör/cihaz alarm testi |`,
  `| ${bt}P${bt} (%14,6) | Çökme, donma, pil tüketimi | Arka planda UI motoru açmadan saf Kotlin servisi | Soğuk açılış & bellek profili |`,
  `| ${bt}S${bt} (%8,9) | Abonelik dayatması ve iade şikâyeti | Tamamen ücretsiz ve tek katmanlı deneyim | Kod/UI denetimi (ödeme duvarı yok) |`,
  `| ${bt}U${bt} (%3,0) | Küçük yazı, karmaşık menü | Büyük varsayılan yazı, %200 fontta sıfır taşma, Basit Mod | ${bt}TextScaler.linear(2.0)${bt} widget testleri |`,
  `| ${bt}G${bt} (%5,6) | Konum ve izleyici endişesi | Konum cihazdan çıkmaz, 0 izleyici SDK'sı | İzin & ağ trafiği denetimi |`,
  `| ${bt}V${bt} (%1,2) | Diyanet ile dakika farkı | Diyanet parametreleriyle kalibrasyon + açık etiket | ${bt}07_PRAYER_TIME_ACCURACY.md${bt} 10.800 olay doğrulaması |`,
  '',
].join('\n');

writeFileSync(resolve(ROOT, 'research/03_REVIEW_MINING.md'), reviewMd, 'utf8');

// 3. 08_PRIVACY_AUDIT.md
const privRows = comp.apps.map((a) => {
  const ds = a.play.dataSafetySummary;
  const dsTxt = ds ? `Paylaşılan: ${ds.sharedDataCount}, Toplanan: ${ds.collectedDataCount}` : 'UNKNOWN';
  const ex = a.exodus;
  const exTxt = ex.status === 'FOUND' ? `[${ex.trackers} izleyici, ${ex.permissions} izin](${ex.url})` : `${ex.status}`;
  const topTrackers = ex.trackerNames?.length ? ex.trackerNames.slice(0, 5).join(', ') + (ex.trackerNames.length > 5 ? '…' : '') : 'Yok / Rapor yok';
  let conflict = 'UNKNOWN';
  if (ex.status === 'FOUND' && ds) {
    if (ex.trackers > 0 && ds.sharedDataCount === 0 && ds.collectedDataCount === 0) {
      conflict = 'ÇELİŞKİ (Beyan 0, Exodus > 0)';
    } else if (ex.trackers >= 5 && ds.sharedDataCount <= 1) {
      conflict = 'OLASI EKSİK BEYAN';
    } else if (ex.trackers === 0) {
      conflict = 'Uyumlu (0 izleyici)';
    } else {
      conflict = 'Beyan mevcut';
    }
  }
  return `| ${a.play.title} | ${a.appId} | ${exTxt} | ${topTrackers} | ${dsTxt} | ${conflict} |`;
}).join('\n');

const privMd = [
  `# A5 — Gizlilik ve İzleyici Denetimi (${bt}research/08_PRIVACY_AUDIT.md${bt})`,
  '',
  'Bu rapor, 20 rakip Android uygulamasının **Exodus Privacy** kamuya açık tarama raporları ile **Google Play Veri Güvenliği** beyanlarını karşılaştırır.',
  '',
  `- **Erişim tarihi:** 7 Aralık 2026 (${bt}CONFIRMED${bt} — ${bt}tools/reviews/fetch_exodus.mjs${bt} ve ${bt}google-play-scraper${bt})`,
  `- **Bizim ürünümüz için hedef (${bt}K6${bt}):** **0 izleyici SDK'sı**, **0 reklam SDK'sı**, konum verisi cihazdan asla çıkmaz.`,
  '',
  '## Exodus Privacy × Google Play Veri Güvenliği Tablosu',
  '',
  '| Uygulama | Paket ID | Exodus Raporu | Tespit Edilen Başlıca İzleyiciler | Play Veri Güvenliği Özeti | Beyan Uyumu |',
  '| --- | --- | --- | --- | --- | --- |',
  privRows,
  '',
  '## Kritik Bulgular (`CONFIRMED`)'.replace(/`/g, bt),
  '',
  `1. **En popüler vakit uygulamalarında yoğun izleyici var:** ${bt}Ezan360${bt} (**28 izleyici**), ${bt}Muslim Pro${bt} (**14 izleyici**), ${bt}Ezan Vakti Pro${bt} (**13 izleyici**) ve ${bt}Athan${bt} (**13 izleyici**) çok sayıda üçüncü taraf reklam ağı (AppLovin, Meta/Facebook Ads, Mintegral, Pangle, Unity3d Ads, InMobi) içerir.`,
  `2. **Veri Güvenliği beyanı çelişkileri:** ${bt}Ezan Vakti Pro${bt} 13 izleyici barındırmasına karşın Play Veri Güvenliği'nde yalnızca 1 paylaşılan veri kategorisi ve 0 toplanan veri bildirmektedir; ${bt}Hayrat Kuran${bt} 3 izleyiciye (Firebase Analytics, Crashlytics, Sentry) karşın 0 paylaşılan / 0 toplanan beyanı vermektedir.`,
  `3. **Sıfır izleyici örnekleri:** ${bt}e-Diyanet${bt} (0 izleyici) ve ${bt}Hasenat Kuran Hatim${bt} (0 izleyici) teknik olarak izleyicisiz yayınlanmanın mümkün olduğunu doğrulamaktadır.`,
  '',
].join('\n');

writeFileSync(resolve(ROOT, 'research/08_PRIVACY_AUDIT.md'), privMd, 'utf8');
console.log('Generated 02_COMPETITORS.md, 03_REVIEW_MINING.md, 08_PRIVACY_AUDIT.md');
