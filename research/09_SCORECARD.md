# A6 — Rakip Puan Kartı (`research/09_SCORECARD.md`)

Master Plan Bölüm 2 ve A6 gereği her derin rakip aynı 100 puanlık rubrikle değerlendirilir. Ölçüm verisi olmayan kriterlerde kural gereği **0 puan verilmez**, **"Veri yetersiz"** (`UNKNOWN`) yazılır.

| Kriter | Ağırlık | Ezan Vakti Pro | e-Diyanet | Muslim Pro | Pillars | Hayrat Kur'an | Bizim Hedef |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Vakit doğruluğu | 20 | Veri yetersiz (`UNKNOWN`) | 20/20 (Resmi kaynak, `CONFIRMED`) | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | Kapsam dışı | ≥ 19/20 (≤ 1–2 dk veya 0 dk Diyanet doğrulaması) |
| Ezan bildirimi güvenilirliği | 20 | Veri yetersiz (yorum şikâyeti `N`: bkz. `03_REVIEW_MINING`) | Veri yetersiz | Veri yetersiz | Veri yetersiz | Kapsam dışı | ≥ %99,5 (20/20 hedefi) |
| Kullanılabilirlik (60+) | 15 | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | ≥ 13/15 (SUS ≥ 85) |
| Özellik kapsamı | 15 | 13/15 (`05_FEATURE_MATRIX`) | 12/15 | 13/15 | 11/15 | 7/15 (Kuran odaklı) | ≥ 14/15 |
| Performans / çevrimdışı | 10 | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | Veri yetersiz (`UNKNOWN`) | ≥ 9/10 (<1 sn açılış, 1 yıl internetsiz) |
| Reklam / ücret deneyimi | 10 | 2/10 (Reklam + IAP, `%R` yüksek) | 10/10 (0 reklam, 0 IAP) | 1/10 (Reklam + abonelik) | 10/10 (0 reklam) | 10/10 (0 reklam) | **10/10** (0 reklam, 0 kilit) |
| Erişilebilirlik / gizlilik | 10 | 1/10 (13 izleyici, `08_PRIVACY_AUDIT`) | 8/10 (0 izleyici, erişilebilirlik `UNKNOWN`) | 1/10 (14 izleyici, `08_PRIVACY_AUDIT`) | 7/10 (1 izleyici: Sentry) | 5/10 (3 izleyici, beyan çelişkisi) | **10/10** (0 izleyici, %200 yazı, TalkBack) |
| **Ölçülen kısmi toplam** | **100** | **16 / 35** *(65 puan veri yetersiz)* | **50 / 55** *(45 puan veri yetersiz)* | **15 / 35** *(65 puan veri yetersiz)* | **28 / 35** *(65 puan veri yetersiz)* | **22 / 35** *(65 puan veri yetersiz)* | **≥ 90 / 100** |

**Kanıt bağlantıları:**

- Reklam & ücret: [`02_COMPETITORS.md`](02_COMPETITORS.md), [`03_REVIEW_MINING.md`](03_REVIEW_MINING.md)
- İzleyiciler & gizlilik: [`08_PRIVACY_AUDIT.md`](08_PRIVACY_AUDIT.md)
- Vakit doğruluğu yöntemi: [`07_PRAYER_TIME_ACCURACY.md`](07_PRAYER_TIME_ACCURACY.md)
- Bildirim testi yöntemi: [`06_RELIABILITY_TESTS.md`](06_RELIABILITY_TESTS.md)
