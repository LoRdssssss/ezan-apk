# Arayüz Çerçevesi Kararı: Flutter vs React Native (G-006)

Bu rapor, ezan vakti ve ibadet uygulaması (**ezan-apk**) için kullanıcı arayüzü (UI) çerçevesi seçimini ağırlıklı ve 100 üzerinden puanlı bir modelle analiz eder.

Durum etiketleri: `CONFIRMED` (resmi çerçeve belgeleri ve paket kayıtlarıyla doğrulanmış), `REPORTED` (üçüncü taraf paket/topluluk verileri), `HYPOTHESIS` (teknik gerekçeli öngörü; yerel karşılaştırmalı ölçüm henüz yapılmamıştır), `UNKNOWN` (yerel ölçüm veya resmi veri bulunmayan). Bu aşamada Flutter ve React Native arasında karşılaştırmalı yerel cihaz/derleme deneyi yapılmamıştır.

---

## 1. Mimari Kapsam ve Temel İlkeler

`research/00_MASTER_PLAN.md`, `research/01_PLAN_CHANGES.md` ve `research/IOS_ALARM.md` doğrultusunda temel kısıtlar:

1. **Yerel Alarm ve Bildirim Çekirdeği (`CONFIRMED`):**
   - Android tarafında `AlarmManager.setAlarmClock`, Direct Boot (`LOCKED_BOOT_COMPLETED`) ve `ForegroundService` (G-004) yerel Kotlin ile yazılacaktır.
   - iOS tarafında iOS 26+ için `AlarmKit`, iOS 18 ve altı sürümler için `UNUserNotificationCenter` 12 günlük kayan pencere (`research/IOS_ALARM.md`, G-005) yerel Swift ile yazılacaktır.
   - UI çerçevesi arka plan alarmı tetiklendiğinde kendi çalışma zamanını ayağa kaldırmak zorunda değildir; alarm tetiklemeleri yerel katmanda çalışır.
2. **Yerel Widget Çekirdeği (`CONFIRMED`):**
   - Android masaüstü widget'ı `RemoteViews` / Jetpack Glance (Kotlin) ile yazılacaktır.
   - iOS masaüstü ve kilit ekranı widget'ı WidgetKit (Swift / SwiftUI) ile yazılacaktır.
   - UI çerçevesinin görevi, hesaplanan vakitleri ve kullanıcı ayarlarını yerel bileşenlerin okuyabileceği ortak depolama alanına (Android `SharedPreferences`, iOS App Group `UserDefaults`) yazmaktır.
3. **Erişilebilirlik ve Hedef Kitle (`CONFIRMED`):**
   - 60+ yaş grubu için %200 yazı tipi ölçeğinde taşma olmamalıdır; TalkBack ve VoiceOver tam desteklenmelidir.
4. **Performans ve Gizlilik (`CONFIRMED`):**
   - Hedef: orta segment Android'de soğuk açılış < 1,0 sn, 0 reklam SDK'sı, 0 izleyici SDK'sı.

---

## 2. Kriter Bazında Teknik Karşılaştırma

### 2.1 Yerel Modül Köprüsü (Native Bridge)

- **Flutter (`CONFIRMED`):**
  - `MethodChannel` / `EventChannel` ikili serileştirme (`StandardMessageCodec`) ile platform katmanıyla haberleşir: [Flutter Platform Channels](https://docs.flutter.dev/platform-integration/platform-channels).
  - Tür güvenli kod üretimi için resmi `pigeon` paketi doğrudan Dart → Kotlin/Swift arayüzü üretir; C++ ara katmanı gerektirmez: [Flutter Pigeon](https://pub.dev/packages/pigeon).
  - C/C++ kütüphaneleri için `dart:ffi` mevcuttur: [Flutter C Interop](https://docs.flutter.dev/platform-integration/c-interop).
- **React Native (`CONFIRMED`):**
  - Yeni Mimari (New Architecture) altında JSI ve TurboModules kullanılır; resmi dokümantasyon JSI'ı şöyle tanımlar: *"C++ object and vice-versa. With a memory reference, you can directly invoke methods without serialization costs."* — [React Native New Architecture](https://reactnative.dev/docs/the-new-architecture/landing-page).
  - Codegen ile üretilen TurboModules altyapısı C++ bağlama ve Android tarafında NDK/CMake derleme zinciri ile birlikte çalışır: [React Native TurboModules](https://reactnative.dev/docs/the-new-architecture/pillars-turbomodules), [Android NDK CMake Guide](https://developer.android.com/ndk/guides/cmake).
- **Değerlendirme (`CONFIRMED` mimari / `HYPOTHESIS` bakım etkisi):** Her iki çerçeve de güçlü yerel köprü sağlar. Flutter `pigeon` C++ / CMake yapılandırma yükü olmadan Kotlin/Swift köprüsü üretir.

### 2.2 Masaüstü Widget Entegrasyonu ve Veri Paylaşımı

- **Platform Gereksinimi (`CONFIRMED`):** Apple [WidgetKit](https://developer.apple.com/documentation/widgetkit) yalnızca Swift/SwiftUI, Android [AppWidgets](https://developer.android.com/develop/ui/views/appwidgets) / [Jetpack Glance](https://developer.android.com/jetpack/compose/glance) ise yalnızca Kotlin/Java kabul eder. İki çerçevede de widget arayüzü yerel yazılır.
- **Veri Paylaşımı Paketleri (`CONFIRMED`):**
  - **Flutter:** [`home_widget`](https://pub.dev/packages/home_widget) — sürüm `0.10.0` (17 Eylül 2026), lisans `BSD-3-Clause`, Android `SharedPreferences` ve iOS App Group `UserDefaults` senkronizasyonu sağlar.
  - **React Native:** [`react-native-widget-extension`](https://github.com/bndkt/react-native-widget-extension) — sürüm `0.3.0` (son GitHub push: 25 Mayıs 2026), lisans `MIT`, Expo config plugin odaklı WidgetKit entegrasyonu sunar; Android widget veri köprüsü ayrı yapılandırılır (`REPORTED`).

### 2.3 Erişilebilirlik (60+ Yaş ve %200 Yazı Ölçeği)

- **Flutter (`CONFIRMED`):** Kendi çizim motoruyla (`Impeller`) çalışır; `MediaQuery.textScalerOf(context)` ve `Semantics` ağacı üzerinden TalkBack/VoiceOver'a bağlanır ([Flutter Accessibility](https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility)). Sabit yükseklikli kutular %200 yazı ölçeğinde taşma (`RenderFlex overflow`) üretebileceği için esnek düzen ve %200 yazı ölçekli widget testleri zorunludur.
- **React Native (`CONFIRMED`):** Yerel platform view'larını (`TextView`, `UILabel`) kullanır; `allowFontScaling`, `accessibilityLabel` ve `accessibilityRole` doğrudan yerel erişilebilirlik API'lerine haritalanır ([React Native Accessibility](https://reactnative.dev/docs/accessibility)).

### 2.4 Uygulama Boyutu ve Soğuk Açılış Performansı

- **Derleme Modelleri (`CONFIRMED`):**
  - **Flutter:** Dart kodu yerel ARM makine koduna AOT derlenir; Android Vulkan / iOS Metal üzerinde ön derlemeli gölgelendiricilerle `Impeller` motorunu kullanır ([Flutter Impeller](https://docs.flutter.dev/perf/impeller), [Flutter App Size](https://docs.flutter.dev/perf/app-size)).
  - **React Native:** Varsayılan olarak Hermes JS motoru ile bytecode çalıştırır ([React Native Hermes](https://reactnative.dev/docs/hermes)).
- **Sayısal Açılış ve Boyut Ölçümleri (`UNKNOWN` — Yerel ölçüm henüz yapılmadı):**
  - Bu çalışma kapsamında her iki çerçeve için boş veya ürün APK/AAB boyutu ve gerçek cihaz soğuk açılış süresi (ms) ölçülmemiştir (`UNKNOWN`).
  - AOT yerel derlemenin yorumlanan/bytecode başlatmaya kıyasla daha düşük açılış gecikmesi ve daha küçük ikili boyut vermesi beklenir (`HYPOTHESIS`); kesin rakamlar Faz C1'de gerçek cihaz üzerinde `am start -W` ve `apk` boyutu ölçümüyle doğrulanacaktır.

### 2.5 Bakım Kolaylığı, Dil ve Vakit Motoru Uyumu

- **Dil ve Araçlar (`CONFIRMED`):** Flutter tekil Dart 3 araç zinciri (`flutter analyze`, `flutter test`, `dart format`) ile çalışır. React Native tarafında TypeScript/JS, Metro, Babel, Gradle ve CMake/NDK katmanları birlikte yönetilir.
- **Vakit Motoru Paketi (`CONFIRMED`):** G-007'deki `adhan` algoritmasının Dart karşılığı [`adhan_dart`](https://pub.dev/packages/adhan_dart) (sürüm `2.0.2`, 25 Kasım 2026, lisans `MIT`, [GitHub](https://github.com/prayer-timetable/adhan_dart)) `pub.dev` üzerinde mevcuttur; alternatif olarak saf astronomik formüller doğrudan Dart olarak yazılabilir.

### 2.6 CI Derleme Süresi ve Maliyet

- **GitHub Actions Karşılaştırması (`UNKNOWN` süre / `HYPOTHESIS` fark):** Bu depoda henüz Flutter veya React Native CI derleme süresi ölçülmemiştir (`UNKNOWN`). C++/NDK derlemesi içermeyen Flutter iş akışının CMake/NDK+Metro içeren React Native iş akışına göre daha kısa sürede tamamlanması öngörülür (`HYPOTHESIS`).

---

## 3. Ağırlıklı Karşılaştırma ve Puanlama Tablosu (100 Üzerinden)

Ağırlık katsayıları 1–10 puanlarının 100 üzerinden katkısını verir:

`Toplam = (K1×2,5) + (K2×2,0) + (K3×1,5) + (K4×1,5) + (K5×1,5) + (K6×1,0)`

| Kriter | Ağırlık | Flutter (1–10) | React Native (1–10) | Not ve Kanıt Düzeyi |
| :--- | :---: | :---: | :---: | :--- |
| **1. Yerel Modül & Alarm Köprüsü** | **%25** | **9,0** | **8,5** | Flutter `pigeon` C++ olmadan Kotlin/Swift köprüsü üretir (`CONFIRMED`); RN TurboModules C++/CMake katmanı içerir (`CONFIRMED`). |
| **2. Erişilebilirlik (60+ Yaş & %200 Font)** | **%20** | **8,0** | **9,5** | RN yerel view metin sarmada daha toleranslıdır (`CONFIRMED`); Flutter disiplinli esnek düzen + %200 test gerektirir (`CONFIRMED`). |
| **3. Performans & Soğuk Açılış (<1,0 sn)** | **%15** | **9,5** | **8,5** | AOT + Impeller mimari avantajı (`CONFIRMED` mimari, `HYPOTHESIS` fark; kesin ms değeri `UNKNOWN`). |
| **4. Widget Desteği & Veri Paylaşımı** | **%15** | **8,5** | **8,0** | İkisi de yerel widget yazar; Flutter `home_widget` (0.10.0, BSD-3-Clause) iki platformu tek pakette sunar (`CONFIRMED`). |
| **5. Bakım Kolaylığı, Dil & Araç Zinciri** | **%15** | **9,0** | **7,5** | Tekil Dart 3 araç zinciri ve `adhan_dart` (2.0.2, MIT) uyumu (`CONFIRMED`). |
| **6. CI Derleme Süresi ve Maliyet** | **%10** | **9,0** | **7,0** | C++ derleme yükü olmaması nedeniyle Flutter lehine öngörü (`HYPOTHESIS`; kesin dk `UNKNOWN`). |
| **TOPLAM SKOR (100 Üzerinden)** | **%100** | **88,00** | **83,25** | **Flutter +4,75 puan farkla öndedir** |

**Hesap doğrulama:**

- **Flutter:** `(9,0×2,5) + (8,0×2,0) + (9,5×1,5) + (8,5×1,5) + (9,0×1,5) + (9,0×1,0) = 22,50 + 16,00 + 14,25 + 12,75 + 13,50 + 9,00 = 88,00`
- **React Native:** `(8,5×2,5) + (9,5×2,0) + (8,5×1,5) + (8,0×1,5) + (7,5×1,5) + (7,0×1,0) = 21,25 + 19,00 + 12,75 + 12,00 + 11,25 + 7,00 = 83,25`
- **Fark:** `88,00 − 83,25 = +4,75`

---

## 4. Net Öneri ve Mimari Karar

**ÖNERİ: Flutter (Dart 3+) Çerçevesi Seçilmiştir.**

1. **AOT + Impeller ve Tek Araç Zinciri:** Gerçek cihaz soğuk açılışı ve APK boyutu Faz C1'de ölçülecek olsa da AOT derleme ve tekil araç zinciri bakım riskini azaltır.
2. **Yerel Alarm ve Widget Sınırının Korunması:** Android `AlarmManager.setAlarmClock` / `ForegroundService` ve iOS `AlarmKit` (iOS 26+) / `UNUserNotificationCenter` (iOS 18 ve altı) katmanları %100 yerel Kotlin/Swift olarak çalışır; UI motoru arka planda başlatılmaz.
3. **Ekosistem Uyumu:** `home_widget` (`BSD-3-Clause`) ve `adhan_dart` (`MIT`) gibi aktif, izleyici içermeyen açık kaynak paketler mevcuttur.

---

## 5. Riskler ve Risk Azaltma (Mitigation) Planı

1. **%200 Yazı Ölçeğinde Taşma (Olasılık: Orta / Etki: Yüksek):** Sabit yükseklik kullanılmaz; `SingleChildScrollView`, `Wrap` ve `Flexible` zorunlu tutulur; `flutter test` içinde `textScaler: TextScaler.linear(2.0)` ile otomatik taşma testi çalıştırılır.
2. **Ekran Okuyucu Etiket Eksikliği (Olasılık: Düşük / Etki: Orta):** Etkileşimli her bileşen `Semantics` ile sarmalanır; en az 48×48 dp (hedef 56×56 dp) dokunma alanı zorunlu tutulur.
3. **Ölçülmemiş Performans / Boyut Varsayımı (Olasılık: Düşük / Etki: Orta):** Faz C iskeletinde (`app/`) `flutter build apk --release` boyutu ve emülatör/cihaz `am start -W` soğuk açılış süresi ölçülerek `CONFIRMED` düzeye çıkarılır.
