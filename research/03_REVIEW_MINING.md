# A2 — Yorum Madenciliği (`research/03_REVIEW_MINING.md`)

Bu rapor, 20 rakip uygulamanın Türkiye Google Play mağazasından toplanan **23,991** gerçek Türkçe kullanıcı yorumunun (`1–3★`: 6821, `4–5★`: 17170) iki eksenli analizini içerir.

- **Veri toplama tarihi:** 7 Aralık 2026 (`CONFIRMED` — `tools/reviews/scrape.mjs`, `tools/reviews/analyze.mjs`)
- **Gizlilik:** Kullanıcı adları kaydedilmemiştir; CSV dosyalarında yalnızca `score, date, version, text` bulunur.
- **Kalibrasyon notu (`UNKNOWN`):** Plan A2'de öngörülen 200 yorumluk insan + denetçi uyum testi henüz yapılmamıştır; sınıflandırma `tools/reviews/analyze.mjs` içindeki deterministik Türkçe kural setiyle yapılmıştır.

---

## 1. Genel Şikâyet Dağılımı (1–3 ★, n = 6821) ve Son 90 Gün Eğilimi (n = 1707)

| Kod | Kategori | 1–3 ★ Sayı | Oran (%) | Son 90 Gün Sayı | Son 90 Gün (%) |
| --- | --- | --- | --- | --- | --- |
| `R` | Reklam (miktar, uygunsuz/müstehcen reklam, açılır pencere) | 3419 | %50.1 | 1331 | %78 |
| `Q` | Kuran (metin, ses, meal, ileri/geri sarma, gezinme) | 1149 | %16.8 | 172 | %10.1 |
| `P` | Performans, çökme, donma, pil tüketimi, boyut | 996 | %14.6 | 159 | %9.3 |
| `N` | Bildirim / ezan gelmedi, geç geldi, sessiz çaldı | 788 | %11.6 | 121 | %7.1 |
| `S` | Abonelik / ücret / iade / kilitli özellik | 604 | %8.9 | 205 | %12 |
| `G` | Gizlilik / aşırı izinler / güvensizlik | 385 | %5.6 | 110 | %6.4 |
| `L` | Konum / şehir / GPS / yurt dışı | 301 | %4.4 | 28 | %1.6 |
| `U` | Arayüz karmaşası, küçük yazı, yaşlı kullanım zorluğu | 202 | %3 | 31 | %1.8 |
| `C` | Dayatılan içerik / bildirim tacizi / spam | 114 | %1.7 | 43 | %2.5 |
| `V` | Yanlış vakit / Diyanet ile uyumsuzluk | 81 | %1.2 | 12 | %0.7 |
| `D` | Veri kaybı (zikir, hatim, ayarların sıfırlanması) | 53 | %0.8 | 5 | %0.3 |
| `X` | Diğer / kısa yorum | 1509 | %22.1 | 180 | %10.5 |

**Ana bulgu:** Düşük yıldızlı şikâyetlerin **%50,1**'i reklamlar (`R`), **%14,6**'sı performans/çökme/pil (`P`), **%11,6**'sı ise kaçan/sessiz ezan bildirimleri (`N`) kaynaklıdır.

---

## 2. Uygulama Bazında Şikâyet Oranları (1–3 ★ İçindeki Yüzde)

| Uygulama | Toplam Yorum | 1–3 ★ | `N` (Bildirim) | `R` (Reklam) | `P` (Perf) | `S` (Ücret) | `V` (Vakit) | `U` (Arayüz) | `Q` (Kuran) | `G` (Gizlilik) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Ezan Vakti Pro: Namaz, Kuran | 3000 | 1481 | %4.2 | %86.6 | %6.7 | %13.5 | %0.3 | %0.8 | %6.6 | %6.3 |
| e-Diyanet | 3000 | 1087 | %28.2 | %34.5 | %19.6 | %1.7 | %1.9 | %6.2 | %19.6 | %7.5 |
| Diyanet: Namaz Vakitleri | 18 | 3 | %0 | %0 | %0 | %0 | %0 | %0 | %0 | %0 |
| Namaz Vakti Pro: Ezan ve Kıble | 1500 | 313 | %20.4 | %28.4 | %21.1 | %2.2 | %2.6 | %2.6 | %13.1 | %2.9 |
| Namaz Vakitleri: Alarm & Kıble | 3000 | 1016 | %13.1 | %67.1 | %11.9 | %16.8 | %2.1 | %2.9 | %4.1 | %3.6 |
| Ayet Online – Kilit Ekranı | 484 | 136 | %10.3 | %64 | %14 | %17.6 | %0.7 | %1.5 | %29.4 | %7.4 |
| Muslim Pro: Namaz Saat, Ezan | 3000 | 712 | %5.6 | %40.3 | %9.7 | %15.6 | %2 | %1 | %11.1 | %4.6 |
| Athan: Namaz Vakitleri, Kur'an | 218 | 51 | %2 | %41.2 | %7.8 | %0 | %0 | %0 | %5.9 | %3.9 |
| Pillars: Namaz Vakitleri | 22 | 4 | %25 | %25 | %0 | %0 | %25 | %0 | %0 | %0 |
| MAWAQIT: Prière, Coran, Adhan | 136 | 18 | %0 | %33.3 | %5.6 | %11.1 | %0 | %5.6 | %11.1 | %0 |
| Namaz Vakti (islamveihsan) | 262 | 20 | %45 | %35 | %5 | %0 | %0 | %0 | %15 | %0 |
| Namaz Vakitleri | 105 | 9 | %22.2 | %11.1 | %11.1 | %0 | %11.1 | %0 | %0 | %0 |
| Ezan360 - Ezan Vakti | 1000 | 195 | %26.2 | %35.9 | %13.3 | %6.7 | %1.5 | %2.6 | %4.6 | %16.4 |
| İslam Vakti - Namaz Vakitleri | 1000 | 241 | %19.5 | %41.5 | %14.9 | %5 | %1.7 | %2.1 | %6.2 | %3.3 |
| Ezan ALARMI | 1000 | 105 | %31.4 | %18.1 | %19 | %1 | %0 | %2.9 | %1.9 | %1.9 |
| Kur’an (Tefsir ve kelime) | 851 | 32 | %0 | %28.1 | %9.4 | %3.1 | %0 | %6.3 | %34.4 | %6.3 |
| Quran for Android - Quran.com | 996 | 86 | %1.2 | %27.9 | %12.8 | %2.3 | %0 | %1.2 | %34.9 | %3.5 |
| Kuran | 3000 | 1089 | %1.6 | %27.5 | %23.4 | %0.7 | %0.1 | %4.8 | %44 | %5 |
| Hasenat Kuran Hatim | 1000 | 131 | %1.5 | %30.5 | %21.4 | %2.3 | %0.8 | %6.1 | %50.4 | %9.9 |
| Tarteel: Kuran Ezberle (AI) | 399 | 92 | %5.4 | %20.7 | %25 | %33.7 | %1.1 | %0 | %17.4 | %4.3 |

---

## 3. Övgü Kategorileri — Kazananlar Matrisi (4–5 ★, n = 17170)

| Övülen Özellik | Bahsedilme Sayısı | Öncelik / Karar |
| --- | --- | --- |
| Sade, anlaşılır ve kolay arayüz | 1458 | MVP / V1'de zorunlu |
| Kuran okuma, meal ve sesli dinleme | 1408 | MVP / V1'de zorunlu |
| Ana ekran / kilit ekranı widget | 469 | MVP / V1'de zorunlu |
| Günlük hadis, dua, esma ve zikirmatik | 436 | MVP / V1'de zorunlu |
| Kıble pusulası | 181 | MVP / V1'de zorunlu |
| Diyanet vakitleriyle uyum | 162 | MVP / V1'de zorunlu |
| Reklamsız deneyim | 155 | MVP / V1'de zorunlu |
| Ezan sesi kalitesi ve makam seçeneği | 87 | MVP / V1'de zorunlu |
| Tam vaktinde gelen güvenilir alarm | 51 | MVP / V1'de zorunlu |
| İnternetsiz çalışma | 30 | MVP / V1'de zorunlu |

---

## 4. Pay Biçme Matrisi (Şikâyet → Gereksinim → Test)

| Şikâyet Kodu | Ölçülen Pazar Kanıtı | Bizim Gereksinimimiz | Doğrulama Testi |
| --- | --- | --- | --- |
| `R` (%50,1) | En büyük şikâyet nedeni: tam ekran/uygunsuz reklamlar | Sıfır reklam SDK'sı, 0 kilitli özellik (K6) | `flutter build apk` bağımlılık + manifest denetimi |
| `N` (%11,6) | "Ezan çalmıyor / sabah alarmı gelmiyor / sessiz" | `setAlarmClock`, Direct Boot, pil sihirbazı, Alarm Sağlığı ekranı | Birim testleri + emülatör/cihaz alarm testi |
| `P` (%14,6) | Çökme, donma, pil tüketimi | Arka planda UI motoru açmadan saf Kotlin servisi | Soğuk açılış & bellek profili |
| `S` (%8,9) | Abonelik dayatması ve iade şikâyeti | Tamamen ücretsiz ve tek katmanlı deneyim | Kod/UI denetimi (ödeme duvarı yok) |
| `U` (%3,0) | Küçük yazı, karmaşık menü | Büyük varsayılan yazı, %200 fontta sıfır taşma, Basit Mod | `TextScaler.linear(2.0)` widget testleri |
| `G` (%5,6) | Konum ve izleyici endişesi | Konum cihazdan çıkmaz, 0 izleyici SDK'sı | İzin & ağ trafiği denetimi |
| `V` (%1,2) | Diyanet ile dakika farkı | Diyanet parametreleriyle kalibrasyon + açık etiket | `07_PRAYER_TIME_ACCURACY.md` 10.800 olay doğrulaması |
