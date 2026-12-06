# A3/A4 — Özellik Matrisi (`research/05_FEATURE_MATRIX.md`)

Bu matris, Türkiye'deki kullanıcıların en çok kullandığı 25 temel özelliği kamuya açık mağaza açıklamaları ve yorum madenciliği (`03_REVIEW_MINING.md`, `02_COMPETITORS.md`) temelinde özetler. Cihaz içi dokunuş sayısı ölçülmediği için dokunuş alanları `UNKNOWN` bırakılmıştır.

| # | Özellik | Ezan Vakti Pro | e-Diyanet | Muslim Pro | Pillars | Bizim Hedef (MVP / V1) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Günlük 6 vakit + geri sayım | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | **MVP** (≤ 0 dokunuş) |
| 2 | Diyanet uyumlu hesaplama | Var (`REPORTED`) | Var (`CONFIRMED`) | Opsiyonel (`REPORTED`) | Opsiyonel (`REPORTED`) | **MVP** (çevrimdışı motor) |
| 3 | 1 yıl internetsiz çalışma | Kısmi (`REPORTED`) | Kısmi (`REPORTED`) | Kısmi (`REPORTED`) | Var (`REPORTED`) | **MVP** (365+ gün) |
| 4 | Vakit bazlı ezan alarmı | Var (`REPORTED`) | Var (`REPORTED`) | Ücretli kilit (`REPORTED`) | Var (`REPORTED`) | **MVP** (`setAlarmClock`) |
| 5 | Önceden hatırlatma (5–45 dk) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | **MVP** |
| 6 | Alarm sağlığı & test alarmı | Yok / kısıtlı (`UNKNOWN`) | Yok (`UNKNOWN`) | Yok (`UNKNOWN`) | Kısmi (`REPORTED`) | **MVP** (zorunlu) |
| 7 | OEM pil sihirbazı (Xiaomi/Samsung) | Kısmi (`REPORTED`) | Kısmi (`REPORTED`) | Kısmi (`REPORTED`) | Var (`REPORTED`) | **MVP** |
| 8 | Reklamsız deneyim | Hayır (13 izleyici) | Evet (`CONFIRMED`) | Hayır (14 izleyici) | Evet (`REPORTED`) | **MVP** (0 reklam, 0 izleyici) |
| 9 | Aboneliksiz / kilitsiz | Hayır (IAP) | Evet | Hayır (IAP) | Evet | **MVP** (%100 ücretsiz) |
| 10 | Ana ekran widget | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | **MVP+** (Android AppWidget + iOS WidgetKit) |
| 11 | İmsakiye / 30 günlük tablo | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | **MVP** |
| 12 | Kerahat vakti uyarısı | Var (`REPORTED`) | Var (`REPORTED`) | Kısmi (`UNKNOWN`) | Yok (`UNKNOWN`) | **MVP** |
| 13 | Hicri takvim & dini günler | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | **MVP** |
| 14 | Kıble pusulası | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | **MVP+** |
| 15 | Zikirmatik (kalıcı sayaç) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | **MVP+** |
| 16 | Esma-ül Hüsna | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Yok (`UNKNOWN`) | **MVP+** (lisans/onay işaretli) |
| 17 | Dualar & günlük hadis bildirimi | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Kısmi (`REPORTED`) | **MVP** (hadis/dua mimarisi) |
| 18 | Basit Mod (60+ yaş büyük punto) | Yok (`REPORTED`) | Yok (`REPORTED`) | Yok (`REPORTED`) | Kısmi (`REPORTED`) | **MVP** (kilitleme dahil) |
| 19 | %200 yazı ölçeği & TalkBack uyumu | `UNKNOWN` | `UNKNOWN` | `UNKNOWN` | `UNKNOWN` | **MVP** (otomatik testli) |
| 20 | Namazdayım / sessize alma hatırlatıcı | Kısmi (`REPORTED`) | Yok (`UNKNOWN`) | Yok (`UNKNOWN`) | Yok (`UNKNOWN`) | **V1** |
| 21 | Kaza & namaz takibi | Var (`REPORTED`) | Yok (`UNKNOWN`) | Var (`REPORTED`) | Var (`REPORTED`) | **V1** |
| 22 | Kuran (Arapça metin + meal) | Var (`REPORTED`) | Var (`REPORTED`) | Ücretli/reklamlı | Yok | **V1** (lisans doğrulaması sonrası) |
| 23 | Kuran sesli dinleme (arka plan, hız) | Kısmi (`REPORTED`) | Var (`REPORTED`) | Ücretli/reklamlı | Yok | **V1** |
| 24 | Çoklu şehir & seyahat modu | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | Var (`REPORTED`) | **MVP** (şehir değiştirme) / **V1** |
| 25 | Konum cihazda kalır (gizlilik) | Hayır (`08_PRIVACY_AUDIT`) | Kısmi (`08_PRIVACY_AUDIT`) | Hayır (`08_PRIVACY_AUDIT`) | Kısmi (`1 izleyici`) | **MVP** (`CONFIRMED` mimari) |
