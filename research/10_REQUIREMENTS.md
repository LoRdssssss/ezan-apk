# A7 — Ürün Gereksinim Dokümanı / PRD (`research/10_REQUIREMENTS.md`)

Bu doküman Faz A bulgularını (`02`–`09` belgeleri) ölçülebilir gereksinimlere (`REQ-*`) ve doğrulama testlerine (`TEST-*`) bağlar.

---

## 1. MVP Gereksinimleri

### `REQ-PRY-001` — Çevrimdışı 1+ Yıllık Vakit Hesaplama

- **Kaynak:** `01_PLAN_CHANGES.md` madde 1 ve 11, `07_PRAYER_TIME_ACCURACY.md`, `03_REVIEW_MINING.md` (`V`)
- **Öncelik:** MVP
- **Kabul kriteri:** İnternet bağlantısı olmadan seçili il/ilçe veya GPS koordinatı için en az 365 günlük 6 vakit (İmsak, Güneş, Öğle, İkindi, Akşam, Yatsı) cihazda hesaplanır; Diyanet yöntemi (18° / 17°, tek gölge boyu, temkinler: güneşe -7, öğleye +5, ikindiye +4, akşama +7, `rounding: nearest`) uygulanır.
- **Test:** `TEST-PRY-001` (Dart birim testleri: 81 il/ilçe, 365 gün, leap day, UTC+3 Türkiye sürekliliği).
- **Lisans / risk:** Açık kaynak astronomik formül / MIT `adhan` uyarlaması (`docs/THIRD_PARTY.md`); Diyanet 0 dk kapısı için `07_PRAYER_TIME_ACCURACY.md` kalibrasyon farkı (≤ 1–2 dk) kullanıcıya açık etiketlenir.

### `REQ-NTF-001` — Güvenilir Android Ezan Alarmı (`setAlarmClock`)

- **Kaynak:** `03_REVIEW_MINING.md` (`N`: %11,6), `06_RELIABILITY_TESTS.md`
- **Öncelik:** MVP
- **Kabul kriteri:** Android'de alarmlar `AlarmManager.setAlarmClock` ile kurulur; uygulama arka planda veya kapatılmışken ForegroundService üzerinden ezan/uyarı sesi çalar ve bildirimde "Durdur" düğmesi sunar.
- **Test:** `TEST-NTF-001` (Kotlin `AlarmPlannerTest` + Android emülatör/cihaz `setAlarmClock` sesli tetikleme testi).

### `REQ-NTF-002` — Yeniden Başlatma, Direct Boot, Saat ve Saat Dilimi Yenileme

- **Kaynak:** `00_MASTER_PLAN.md` S5/S7, `01_PLAN_CHANGES.md` madde 4, `06_RELIABILITY_TESTS.md`
- **Öncelik:** MVP
- **Kabul kriteri:** `BOOT_COMPLETED`, `LOCKED_BOOT_COMPLETED` (kilit açılmadan), `TIME_SET`, `TIMEZONE_CHANGED` ve `ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED` yayınlarında alarmlar otomatik yeniden planlanır.
- **Test:** `TEST-NTF-002` (Unit test + AndroidManifest `directBootAware` + emülatör broadcast/reboot doğrulaması).

### `REQ-NTF-003` — Alarm Sağlığı Ekranı, İzin Geri Alma Tespiti, Pil Sihirbazı ve Test Alarmı

- **Kaynak:** `01_PLAN_CHANGES.md` madde 6 ve 8, `IOS_ALARM.md`, `06_RELIABILITY_TESTS.md`
- **Öncelik:** MVP
- **Kabul kriteri:** Uygulama kesin alarm (`canScheduleExactAlarms`), bildirim izni (`POST_NOTIFICATIONS`) ve pil kısıtlamasını denetler; izin geri alındığında ana ekranda uyarı gösterir, marka bazlı (Xiaomi/Samsung) ayar yönlendirmesi ve "+10 sn Test Alarmı" düğmesi sunar. iOS tarafında iOS 26+ `AlarmKit` ve iOS 18 ve altı 12 günlük kayan pencere durumu raporlanır.
- **Test:** `TEST-NTF-003` (Widget testi + Kotlin izin kontrolü + emülatör test alarmı).

### `REQ-UI-001` — "Ana Ekran Tek Soru", Büyük Punto, %200 Yazı Ölçeği ve Basit Mod

- **Kaynak:** `00_MASTER_PLAN.md` B1–B2, `03_REVIEW_MINING.md` (`U`: %3,0; övgü: `sade_arayuz` 1.458)
- **Öncelik:** MVP
- **Kabul kriteri:** Ana ekranda aktif vakit, sonraki vakte geri sayım ve 6 vakit okunur biçimde görünür. Tüm ekranlar `TextScaler.linear(2.0)` (%200 yazı ölçeği) altında sıfır taşma (`RenderFlex overflow = 0`) verir. Dokunma hedefleri ≥ 56 dp. "Basit Mod" (60+ yaş) ve isteğe bağlı ayar kilidi tek dokunuşla açılır; tüm etkileşimli öğelerde `Semantics` etiketi vardır.
- **Test:** `TEST-UI-001` (Flutter widget testleri: `textScaler: TextScaler.linear(2.0)`, TalkBack `Semantics` doğrulaması, Basit Mod geçişi).

### `REQ-PRV-001` — Sıfır Reklam, Sıfır İzleyici, Konum Cihazda Kalır

- **Kaynak:** `00_MASTER_PLAN.md` K6, `03_REVIEW_MINING.md` (`R`: %50,1, `G`: %5,6), `08_PRIVACY_AUDIT.md`
- **Öncelik:** MVP
- **Kabul kriteri:** Uygulamada `INTERNET` izni ya hiç yoktur ya da ağ çağrısı yapılmaz (GPS/ilçe konumu cihaz dışına çıkmaz); 0 reklam SDK'sı, 0 analitik/izleyici SDK'sı.
- **Test:** `TEST-PRV-001` (Merged `AndroidManifest.xml` denetimi, `pubspec.yaml` bağımlılık taraması, APK DEX/izin denetimi).

### `REQ-FEA-001` — İmsakiye, Kerahat Vakti ve Hicri Takvim / Dini Günler

- **Kaynak:** `01_PLAN_CHANGES.md` madde 8, `05_FEATURE_MATRIX.md`
- **Öncelik:** MVP
- **Kabul kriteri:** 30 günlük ve aylık imsakiye tablosu çevrimdışı listelenir; kerahat vakitleri (Güneş doğuşundan sonraki ~45 dk, Zeval/öğleden önce ~45 dk, Akşama ~45 dk kala) ana ekranda uyarı olarak gösterilir; Hicri tarih ve önemli dini günler çevrimdışı gösterilir.
- **Test:** `TEST-FEA-001` (Birim ve widget testleri).

### `REQ-FEA-002` — Kıble Pusulası, Zikirmatik, Esma, Dualar, Hadis ve Masaüstü Widget

- **Kaynak:** `00_MASTER_PLAN.md` B1 & C4–C5, `03_REVIEW_MINING.md` (övgü: `widget` 469, `hadis_dua` 436, `kible` 181)
- **Öncelik:** MVP+
- **Kabul kriteri:**
  - Kıble ekranı cihaz koordinatına göre gerçek Kıble açısını (Mekke Kabe 21.4225°, 39.8262°) ve saat yönü pusula sapmasını gösterir; kalibrasyon uyarısı içerir.
  - Zikirmatik sayaçları yerel depolamada kalıcıdır (`D` veri kaybı = 0).
  - Android Ana Ekran Widget'ı (`AppWidgetProvider`, Kotlin) ve iOS `WidgetKit` (`native/ios/`) sonraki vakti ve zamanı gösterir.
  - Hadis/Dua/Esma JSON içerikleri yalnızca lisansı ve ilahiyatçı onay durumu `docs/LICENSES.md`'de kayıtlı öğelerden oluşur; onaysız metin "İlahiyatçı onayı bekliyor" etiketi olmadan yayınlanmaz.
- **Test:** `TEST-FEA-002` (Kıble matematik birim testi, Zikirmatik kalıcılık testi, widget testi, lisans şeması testi).

---

## 2. V1 Gereksinimleri (Uygulama İçi Hazırlık + İlerleyen Sürüm)

### `REQ-V1-001` — Namaz & Kaza Takibi ve Namazdayım Sessiz Modu

- **Kaynak:** `00_MASTER_PLAN.md` bölüm 10, `05_FEATURE_MATRIX.md`
- **Öncelik:** V1 (MVP içinde yerel kaza/vakit takip modülü hazır)
- **Kabul kriteri:** Kullanıcı kıldığı vakitleri ve kaza borçlarını yerel SQLite/SharedPreferences'ta takip eder; veri sıfırlanmaz.
- **Test:** `TEST-V1-001` (Kalıcılık widget/birim testi).

### `REQ-V1-002` — Kuran Okuma Altyapısı (Lisanslı Kaynak Onayıyla)

- **Kaynak:** `03_REVIEW_MINING.md` (`Q`: %16,8; övgü: `kuran_ses_meal` 1.408), `01_PLAN_CHANGES.md` madde 8
- **Öncelik:** V1 (Kuran tam modülü V1; lisanslı Arapça metin/meal onayı `docs/LICENSES.md` olmadan üçüncü taraf metin eklenmez)
- **Kabul kriteri:** Sure listesi, kaldığı yer/hatim takibi, ses/hız kontrolü arayüzü ve veri sözleşmesi hazırdır; üçüncü taraf Kuran metni/meali yalnızca yazılı lisans doğrulandıktan sonra etkinleştirilir.
- **Test:** `TEST-V1-002` (Lisans doğrulama kapısı + hatim takip testi).
