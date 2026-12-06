# A5 — Gizlilik ve İzleyici Denetimi (`research/08_PRIVACY_AUDIT.md`)

Bu rapor, 20 rakip Android uygulamasının **Exodus Privacy** kamuya açık tarama raporları ile **Google Play Veri Güvenliği** beyanlarını karşılaştırır.

- **Erişim tarihi:** 7 Aralık 2026 (`CONFIRMED` — `tools/reviews/fetch_exodus.mjs` ve `google-play-scraper`)
- **Bizim ürünümüz için hedef (`K6`):** **0 izleyici SDK'sı**, **0 reklam SDK'sı**, konum verisi cihazdan asla çıkmaz.

## Exodus Privacy × Google Play Veri Güvenliği Tablosu

| Uygulama | Paket ID | Exodus Raporu | Tespit Edilen Başlıca İzleyiciler | Play Veri Güvenliği Özeti | Beyan Uyumu |
| --- | --- | --- | --- | --- | --- |
| Ezan Vakti Pro: Namaz, Kuran | com.mobilexsoft.ezanvakti | [13 izleyici, 42 izin](https://reports.exodus-privacy.eu.org/en/reports/com.mobilexsoft.ezanvakti/latest/) | Amazon Advertisement, AppLovin (MAX and SparkLabs), Facebook Ads, Fyber, Google AdMob… | Paylaşılan: 1, Toplanan: 0 | OLASI EKSİK BEYAN |
| e-Diyanet | tr.gov.diyanet.mobileapp.dib | [0 izleyici, 26 izin](https://reports.exodus-privacy.eu.org/en/reports/tr.gov.diyanet.mobileapp.dib/latest/) | Yok / Rapor yok | Paylaşılan: 0, Toplanan: 0 | Uyumlu (0 izleyici) |
| Diyanet: Namaz Vakitleri | com.ezanvaktiproapp | HTTP_404 | Yok / Rapor yok | Paylaşılan: 2, Toplanan: 10 | UNKNOWN |
| Namaz Vakti Pro: Ezan ve Kıble | com.ravzasoft.yilliknamazvaktiturkiye | [3 izleyici, 21 izin](https://reports.exodus-privacy.eu.org/en/reports/com.ravzasoft.yilliknamazvaktiturkiye/latest/) | Google AdMob, Google CrashLytics, Google Firebase Analytics | Paylaşılan: 4, Toplanan: 5 | Beyan mevcut |
| Namaz Vakitleri: Alarm & Kıble | com.simsekburak.android.namazvakitleri | [6 izleyici, 27 izin](https://reports.exodus-privacy.eu.org/en/reports/com.simsekburak.android.namazvakitleri/latest/) | Facebook Ads, Google AdMob, Google CrashLytics, Google Firebase Analytics, IAB Open Measurement… | Paylaşılan: 0, Toplanan: 6 | OLASI EKSİK BEYAN |
| Ayet Online – Kilit Ekranı | com.glmtr.ayetonline | HTTP_404 | Yok / Rapor yok | Paylaşılan: 0, Toplanan: 0 | UNKNOWN |
| Muslim Pro: Namaz Saat, Ezan | com.bitsmedia.android.muslimpro | [14 izleyici, 55 izin](https://reports.exodus-privacy.eu.org/en/reports/com.bitsmedia.android.muslimpro/latest/) | Amazon Advertisement, AppLovin (MAX and SparkLabs), ChartBoost, Facebook Ads, Facebook Analytics… | Paylaşılan: 14, Toplanan: 14 | Beyan mevcut |
| Athan: Namaz Vakitleri, Kur'an | com.athan | [13 izleyici, 35 izin](https://reports.exodus-privacy.eu.org/en/reports/com.athan/latest/) | ACRA, ChartBoost, Facebook Ads, Facebook Analytics, Facebook Login… | Paylaşılan: 0, Toplanan: 2 | OLASI EKSİK BEYAN |
| Pillars: Namaz Vakitleri | com.pillars.pillars | [1 izleyici, 19 izin](https://reports.exodus-privacy.eu.org/en/reports/com.pillars.pillars/latest/) | Sentry | Paylaşılan: 1, Toplanan: 0 | Beyan mevcut |
| MAWAQIT: Prière, Coran, Adhan | com.kanout.mawaqit | [2 izleyici, 35 izin](https://reports.exodus-privacy.eu.org/en/reports/com.kanout.mawaqit/latest/) | Google Firebase Analytics, Sentry | Paylaşılan: 2, Toplanan: 1 | Beyan mevcut |
| Namaz Vakti (islamveihsan) | com.erkammedya.namazvakti | HTTP_404 | Yok / Rapor yok | Paylaşılan: 0, Toplanan: 0 | UNKNOWN |
| Namaz Vakitleri | com.nevmara.vakitler | HTTP_404 | Yok / Rapor yok | Paylaşılan: 0, Toplanan: 0 | UNKNOWN |
| Ezan360 - Ezan Vakti | com.ezanvakti.namazvakitleri | [28 izleyici, 53 izin](https://reports.exodus-privacy.eu.org/en/reports/com.ezanvakti.namazvakitleri/latest/) | Amazon Advertisement, AppLovin (MAX and SparkLabs), Appodeal Stack, BidMachine, ChartBoost… | Paylaşılan: 4, Toplanan: 0 | Beyan mevcut |
| İslam Vakti - Namaz Vakitleri | com.alikesebi.islamvakti | [6 izleyici, 43 izin](https://reports.exodus-privacy.eu.org/en/reports/com.alikesebi.islamvakti/latest/) | Facebook Ads, Google AdMob, Google CrashLytics, Google Firebase Analytics, IAB Open Measurement… | Paylaşılan: 5, Toplanan: 0 | Beyan mevcut |
| Ezan ALARMI | com.ufukmarmara.ezan | [2 izleyici, 13 izin](https://reports.exodus-privacy.eu.org/en/reports/com.ufukmarmara.ezan/latest/) | Google AdMob, Google Firebase Analytics | Paylaşılan: 0, Toplanan: 3 | Beyan mevcut |
| Kur’an (Tefsir ve kelime) | com.greentech.quran | [2 izleyici, 18 izin](https://reports.exodus-privacy.eu.org/en/reports/com.greentech.quran/latest/) | Google CrashLytics, Google Firebase Analytics | Paylaşılan: 0, Toplanan: 8 | Beyan mevcut |
| Quran for Android - Quran.com | com.quran.labs.androidquran | [2 izleyici, 11 izin](https://reports.exodus-privacy.eu.org/en/reports/com.quran.labs.androidquran/latest/) | Google CrashLytics, Google Firebase Analytics | Paylaşılan: 0, Toplanan: 6 | Beyan mevcut |
| Kuran | com.hayteknoloji.hayrat.mkuran | [3 izleyici, 10 izin](https://reports.exodus-privacy.eu.org/en/reports/com.hayteknoloji.hayrat.mkuran/latest/) | Google CrashLytics, Google Firebase Analytics, Sentry | Paylaşılan: 0, Toplanan: 0 | ÇELİŞKİ (Beyan 0, Exodus > 0) |
| Hasenat Kuran Hatim | net.hasenat.android.hatim | [0 izleyici, 5 izin](https://reports.exodus-privacy.eu.org/en/reports/net.hasenat.android.hatim/latest/) | Yok / Rapor yok | Paylaşılan: 0, Toplanan: 0 | Uyumlu (0 izleyici) |
| Tarteel: Kuran Ezberle (AI) | com.mmmoussa.iqra | [2 izleyici, 23 izin](https://reports.exodus-privacy.eu.org/en/reports/com.mmmoussa.iqra/latest/) | MixPanel, Sentry | Paylaşılan: 0, Toplanan: 12 | Beyan mevcut |

## Kritik Bulgular (`CONFIRMED`)

1. **En popüler vakit uygulamalarında yoğun izleyici var:** `Ezan360` (**28 izleyici**), `Muslim Pro` (**14 izleyici**), `Ezan Vakti Pro` (**13 izleyici**) ve `Athan` (**13 izleyici**) çok sayıda üçüncü taraf reklam ağı (AppLovin, Meta/Facebook Ads, Mintegral, Pangle, Unity3d Ads, InMobi) içerir.
2. **Veri Güvenliği beyanı çelişkileri:** `Ezan Vakti Pro` 13 izleyici barındırmasına karşın Play Veri Güvenliği'nde yalnızca 1 paylaşılan veri kategorisi ve 0 toplanan veri bildirmektedir; `Hayrat Kuran` 3 izleyiciye (Firebase Analytics, Crashlytics, Sentry) karşın 0 paylaşılan / 0 toplanan beyanı vermektedir.
3. **Sıfır izleyici örnekleri:** `e-Diyanet` (0 izleyici) ve `Hasenat Kuran Hatim` (0 izleyici) teknik olarak izleyicisiz yayınlanmanın mümkün olduğunu doğrulamaktadır.
