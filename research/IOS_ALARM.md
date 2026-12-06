# iOS Ezan Alarmı Değerlendirmesi (G-005)

Bu rapor, iOS platformunda güvenilir, internetsiz ve kesintisiz ezan alarmı çalıştırmak için mevcut mimari seçenekleri, Apple'ın resmi yetenek ve kısıtlamalarını inceler.

Durum etiketleri: `CONFIRMED` (resmi Apple belgeleriyle doğrulanmış), `REPORTED` (kamuya açık üçüncü taraf istatistikleri veya geliştirici raporları), `HYPOTHESIS` (teknik öngörü, cihaz testi gerektirir), `UNKNOWN` (kamuya açık resmi veri bulunmayan). Bu çalışma kapsamında fiziksel iOS cihazında yerel alarm testi **yapılmamıştır**.

---

## 1. AlarmKit (iOS 26+) Yetenekleri ve Sınırları

Apple, WWDC25 kapsamında iOS 26 ile birlikte üçüncü taraf alarm ve zamanlayıcı uygulamaları için **AlarmKit** çatısını duyurmuştur (Apple, iOS 18'den doğrudan iOS 26 sürüm numarasına geçmiştir; iOS 19–25 sürümleri yoktur).

### 1.1 Temel Yetenekler

- **Sistem Düzeyinde Alarm ve Odak Aşımı (`CONFIRMED`):** AlarmKit, sistem düzeyinde alarm planlama altyapısı sağlar ve kullanıcı yetkilendirdiğinde Focus (Odak / Rahatsız Etmeyin) ve sessiz anahtar durumunu aşacak biçimde sistem alarmı olarak sunulur.
  - Kaynak: [Apple Developer Documentation — AlarmKit](https://developer.apple.com/documentation/alarmkit)
- **Kilit Ekranı, Canlı Etkinlikler ve StandBy Desteği (`CONFIRMED`):** AlarmKit, `AlarmAttributes` ve `AlarmPresentation` yapıları üzerinden ActivityKit / WidgetKit ile kilit ekranı ve Dynamic Island sunumunu destekler.
  - Kaynak: [Apple Developer Documentation — AlarmAttributes](https://developer.apple.com/documentation/alarmkit/alarmattributes)
- **App Intents ile Etkileşim (`CONFIRMED`):** Alarm uyarılarında durdurma veya ikincil aksiyonlar `AlarmManager` üzerinden App Intents ile bağlanabilir.
  - Kaynak: [Apple Developer Documentation — AlarmManager](https://developer.apple.com/documentation/alarmkit/alarmmanager)
- **Özel Ses ve Süre Davranışı (`CONFIRMED` / `UNKNOWN`):**
  - `AlertConfiguration.AlertSound` ile uygulama paketindeki özel ses dosyası atanabilir (`CONFIRMED`).
  - Klasik yerel bildirimlerdeki (`UNNotificationSound`) 30 saniye sınırı belgelenmiş iken, AlarmKit tarafında özel ses dosyasının azami tek parça uzunluğuna ilişkin resmi bir üst sınır rakamı kamuya açık belgelerde belirtilmemiştir (`UNKNOWN`). AlarmKit sesleri alarm durdurulana kadar döngüyle çalınabilmektedir (`REPORTED`); cihazda tam uzunlukta ezan kaydı davranışı Faz C Xcode/cihaz testinde doğrulanacaktır.

### 1.2 İzin Akışı ve Kapasite Sınırları

- **Yetkilendirme Gereksinimi (`CONFIRMED`):** `AlarmManager.shared.requestAuthorization()` ile kullanıcıdan izin alınmalı ve `Info.plist` dosyasına `NSAlarmKitUsageDescription` anahtarı eklenmelidir.
  - Kaynak: [Apple Developer Documentation — AlarmManager](https://developer.apple.com/documentation/alarmkit/alarmmanager)
- **Azami Bekleyen Alarm Sayısı (`CONFIRMED` API / `UNKNOWN` Sayısal Sınır):**
  - `AlarmManager.AlarmError.maximumLimitReached` ("A maximum number of alarms is already scheduled.") hata durumu resmi belgelerde tanımlıdır; yani sistem uygulama başına bir üst sınır uygular (`CONFIRMED`).
  - Ancak Apple resmi belgelerinde bu sınır için sabit bir tamsayı (ör. 64 veya 1.825) **yayımlamamaktadır** (`UNKNOWN`). Bu nedenle 1 yıllık (5 vakit × 365 gün = 1.825) alarmın tek seferde kurulup kurulamayacağı bilinmemektedir; uygulamada `maximumLimitReached` hatasını yakalayan kayan pencere yedeği tasarlanmalıdır (`HYPOTHESIS`).
  - Kaynak: [Apple Developer Documentation — AlarmError.maximumLimitReached](https://developer.apple.com/documentation/alarmkit/alarmmanager/alarmerror/maximumlimitreached)
- **Sürüm Kısıtı (`CONFIRMED`):** Yalnızca iOS 26 ve üzeri cihazlarda kullanılabilir (`#available(iOS 26, *)`).

---

## 2. iOS 26 Öncesi (iOS 18 ve Altı) için `UNUserNotificationCenter` ve Kısıtlamalar

iOS 26 öncesi sürümlerde (iOS 18 ve altı) arka planda internetsiz ve zamanlanmış uyarılar için standart mekanizma `UNUserNotificationCenter` yerel bildirimleridir.

### 2.1 64 Bekleyen Bildirim Sınırı (`CONFIRMED`)

- Apple, uygulama başına aynı anda en fazla **64 bekleyen yerel bildirim** (`UNNotificationRequest`) planlanmasına izin verir; sınır aşıldığında en yakın tarihteki 64 bildirim saklanır ve sonrakiler sistem tarafından atılır.
  - Kaynak: [Apple Developer Documentation — UNUserNotificationCenter](https://developer.apple.com/documentation/usernotifications/unusernotificationcenter)

### 2.2 Ses Süresi Sınırı (`CONFIRMED`)

- `UNNotificationSound` ile kullanılan özel bildirim sesleri **30 saniyeden kısa** olmak zorundadır; 30 saniye ve üzerindeki dosyalar sistem tarafından reddedilerek varsayılan ses çalınır. Bu nedenle bildirim mekanizmasında en fazla 29 saniyelik ezan başlangıcı / kısa uyarı sesi kullanılabilir.
  - Kaynak: [Apple Developer Documentation — UNNotificationSound](https://developer.apple.com/documentation/usernotifications/unnotificationsound)

### 2.3 Sessiz Mod ve Odak (Focus) Aşımı Kısıtı (`CONFIRMED` / `REPORTED`)

- Standart yerel bildirimler fiziksel sessiz anahtarını ve Odak / Rahatsız Etmeyin filtrelerini aşamaz (`CONFIRMED`).
- Bunu aşan `UNNotificationInterruptionLevel.critical` (`com.apple.developer.usernotifications.critical-alerts`) yetkisi Apple'ın özel onayına tabidir (`CONFIRMED`); Apple bu hakkı tıbbi acil durum, ev güvenliği ve kamu güvenliği uygulamalarına tahsis etmekte olup genel namaz/alarm uygulamalarına verilmediği geliştirici topluluğunca bildirilmektedir (`REPORTED`).
  - Kaynak: [Apple Developer Documentation — UNNotificationInterruptionLevel.critical](https://developer.apple.com/documentation/usernotifications/unnotificationinterruptionlevel/critical)
  - Başvuru formu: [Apple Developer — Request Critical Alerts](https://developer.apple.com/contact/request/critical-alerts)

### 2.4 Kayan Pencere (Sliding Window) Stratejisi (`CONFIRMED` sınır / `HYPOTHESIS` mekanizma)

- **64 bildirim sınırı (`CONFIRMED`):** Günde 5 vakit alarm planlandığında 64 bildirim teorik olarak 12 gün + 4 vakit (≈ 12 tam gün) kapsar.
- **Kayan pencere ve arka plan yenileme (`HYPOTHESIS`):**
  1. Uygulama her ön plana geldiğinde bekleyen bildirimler temizlenir (`removeAllPendingNotificationRequests()`) ve önümüzdeki 12 günün (60 vakit) bildirimi yeniden kurulur.
  2. Arka planda `BGAppRefreshTask` ile sistemin uygun gördüğü aralıklarda pencere ileri kaydırılır; ancak iOS arka plan görev sıklığını garanti etmez.
  3. Kullanıcı 12 gün boyunca uygulamayı hiç açmaz ve sistem arka plan görevi çalıştırmazsa 13. gün alarmlar durur. Bu nedenle ana ekranda "Kalan Güvenli Alarm Günü" göstergesi yer almalıdır.

---

## 3. Türkiye'de iOS Sürüm Dağılımı ve Cihaz Uyumluluğu

- **Türkiye iOS Sürüm Dağılımı (`UNKNOWN`):** Apple, ülke bazında (Türkiye özelinde) iOS sürüm dağılım oranlarını kamuya açık olarak yayımlamamaktadır.
- **Türkiye Mobil İşletim Sistemi Pazar Payı (`REPORTED`):** Statcounter Türkiye verilerine göre mobil işletim sistemi dağılımı Android ≈ %78,44 ve iOS ≈ %21,56 seviyesindedir (erişim tarihi: 7 Aralık 2026).
  - Kaynak: [Statcounter Global Stats — Mobile OS Market Share Turkey](https://gs.statcounter.com/os-market-share/mobile/turkey)
- **iOS 26 Resmi Cihaz Uyumluluğu (`CONFIRMED`):** Apple'ın resmi uyumluluk listesine göre iOS 26; iPhone 11, iPhone SE (2. nesil) ve daha yeni modelleri desteklemektedir; iPhone XR, XS ve daha eski cihazlar iOS 18'de kalmaktadır. Ayrıca tüm uyumlu kullanıcıların anında iOS 26'ya geçmediği varsayımı (`HYPOTHESIS`) altında yalnızca AlarmKit hedeflemek, iOS 18 ve altı cihaz sahiplerini tamamen alarmsız bırakma riski taşır.
  - Kaynak: [Apple Support — iOS 26 Uyumlu Modeller / iOS 18 Güncelleme Listesi](https://support.apple.com/en-us/121115)

---

## 4. Puanlı Karar Tablosu ve Öneri

Seçenekler 1–10 arası puanlanmıştır (10 en iyi). Ağırlıklı toplam formülü:

`Toplam = (Sessiz×0,30) + (Ses×0,20) + (Dayanıklılık×0,25) + (Kapsam×0,15) + (Bakım×0,10)`

| Kriter (Ağırlık) | Seçenek 1 (S1): Saf `UNUserNotificationCenter` | Seçenek 2 (S2): Saf `AlarmKit` (iOS 26+) | Seçenek 3 (S3): Hibrit (iOS 26+ `AlarmKit`, altı `UNUserNotificationCenter`) |
| :--- | :--- | :--- | :--- |
| **Sessiz Mod & Odak Aşımı (%30)** | 2 (Aşamaz) | 10 (Sistem alarmı) | 8 (iOS 26+'da tam, iOS 18 ve altında standart bildirim) |
| **Ses Süresi / Tam Ezan (%20)** | 3 (< 30 sn kısıtı) | 10 (Uzun/döngülü alarm sesi) | 8 (iOS 26+'da tam, iOS 18 ve altında 29 sn) |
| **1 Yıl İnternetsiz Dayanıklılık (%25)** | 3 (Maks 12 gün kayan pencere) | 5 (`UNKNOWN`: `maximumLimitReached` sınırı belgelenmemiş) | 5 (iOS 26+ kapasite `UNKNOWN`, eskide 12 gün pencere) |
| **Cihaz / Sürüm Kapsamı (%15) — Eleme Koşulu** | 10 (Tüm sürümler) | 4 (Yalnız iOS 26+ — **Elenir**) | 10 (Tüm desteklenen iOS sürümleri) |
| **Geliştirme / Bakım Kolaylığı (%10)** | 7 (Tek API, pencere bakımı) | 8 (Tek modern API) | 6 (İki ayrı motor + test yükü) |
| **Ağırlıklı Puan (Toplam / 10)** | **4,15** | **7,65** *(Eleme dışı)* | **7,35** *(Seçilen)* |

**Hesap doğrulama:**

- `S1 = (2×0,30) + (3×0,20) + (3×0,25) + (10×0,15) + (7×0,10) = 0,60 + 0,60 + 0,75 + 1,50 + 0,70 = 4,15`
- `S2 = (10×0,30) + (10×0,20) + (5×0,25) + (4×0,15) + (8×0,10) = 3,00 + 2,00 + 1,25 + 0,60 + 0,80 = 7,65`
- `S3 = (8×0,30) + (8×0,20) + (5×0,25) + (10×0,15) + (6×0,10) = 2,40 + 1,60 + 1,25 + 1,50 + 0,60 = 7,35`

### Öneri ve Mimari Karar

S2 tek API olması ve iOS 26+ üzerindeki yetenekleri nedeniyle ham puanda `7,65` alsa da, **iOS 18 ve altı sürümleri kullanan cihazları tamamen alarmsız bıraktığı için "Cihaz / Sürüm Kapsamı" eleme koşulunu geçemez**. Kalan seçenekler arasında **Seçenek 3 (Hibrit Strateji)** (`7,35 > 4,15`) seçilmiştir:

1. **iOS 26 ve üzeri:** `AlarmKit` (`AlarmManager`) kullanılır; `maximumLimitReached` hatasına karşı kayan pencere ile planlama yapılır ve ses uzunluğu davranışı Faz C'de fiziksel iPhone üzerinde doğrulanır.
2. **iOS 18 ve altı:** `UNUserNotificationCenter` ile 12 günlük (60 vakit) kayan pencere ve < 30 sn özel uyarı sesi kullanılır; `BGAppRefreshTask` ile yenileme denenir.
3. **Alarm Sağlık Ekranı:** Kullanıcıya mevcut iOS alarm motoru (`AlarmKit` veya `12 Günlük Bildirim Penceresi`) ve kalan güvenli alarm günü şeffaf biçimde gösterilir.
