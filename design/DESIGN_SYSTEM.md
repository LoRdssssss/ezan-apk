# Tasarım Sistemi — Vakit Rehberi (`design/DESIGN_SYSTEM.md`)

Bu tasarım sistemi Faz A bulgularından (`03_REVIEW_MINING.md` — `U` ve `sade_arayuz` verileri, `04_SCREEN_INVENTORY.md`) çıkarılmıştır.

---

## 1. Bilgi Mimarisi ("Ana Ekran Tek Soru" İlkesi)

Kullanıcı uygulamayı açtığında yalnızca **tek bir ana soruya** yanıt alır: *"Şu anki vakit ne ve sonraki vakte ne kadar kaldı?"*

```text
Ana Ekran (Vakitler — 0 dokunuş)
├── İmsakiye (30 gün / Ramazan / Hicri & Dini Günler) — 1 dokunuş
├── Kıble Pusulası (Manyetometre + Kalibrasyon + Derece) — 1 dokunuş
├── Zikir & İbadet (Zikirmatik, Kaza Takibi, Esma/Dua/Kuran Taslağı) — 1 dokunuş
├── Alarm & Sağlık (Vakit alarmları, +10 sn Test, Pil Sihirbazı) — 1 dokunuş
└── Basit Mod (60+ Yaş Dev Punto + İsteğe Bağlı Ayar Kilidi) — 1 dokunuş
```

---

## 2. Renk Kimliği ve WCAG AA Kontrast (`CONFIRMED` Hesap)

Rakiplerden hiçbir renk veya ikon kopyalanmamıştır (`K4`). Zümrüt yeşili + sıcak fildişi (açık mod) ve derin gece laciverdi/zümrüdü (karanlık mod) kullanılmıştır:

| Rol | Açık Mod (Hex) | Karanlık Mod (Hex) | Kontrast (AA ≥ 4,5:1) |
| --- | --- | --- | --- |
| Ana Arka Plan | `#F7F5EF` | `#0F1714` | — |
| Kart Yüzeyi | `#FFFFFF` | `#182420` | — |
| Ana Metin | `#111C18` | `#F3F5F2` | > 14:1 (AAA) |
| İkincil Metin | `#41544D` | `#B8C7C0` | > 7:1 (AAA) |
| Ana Vurgu (Zümrüt) | `#125B44` | `#34B38A` | > 6,5:1 (AA/AAA) |
| Uyarı / Kerahat | `#8A4B00` | `#F5B041` | > 5,5:1 (AA) |
| Hata / İzin Eksik | `#9E1C1C` | `#F28B82` | > 5,5:1 (AA) |

---

## 3. Tipografi, Büyük Punto ve %200 Yazı Ölçeği Kuralı

- **Varsayılan gövde metni:** 18 sp (standart 14 sp yerine 60+ yaş okunabilirliği için büyütülmüştür).
- **Aktif vakit ve geri sayım:** 42 sp kalın, `tabularFigures` (`fontFeatures: [FontFeature.tabularFigures()]`) ile sayılar zıplamaz.
- **Basit Mod:** Aktif vakit 28 sp, geri sayım 48 sp, günlük vakitler 24 sp, yalnızca tek sütun düzen.
- **%200 Ölçek Kuralı:** Sabit yükseklik (`height: 50`) yasaktır; tüm kartlar `Expanded` / `Flexible` / `Wrap` / `SingleChildScrollView` ile sarılır ve `TextScaler.linear(2.0)` ile otomatik test edilir.
- **Dokunma Alanı:** Tüm düğmeler ve liste satırları en az **56 dp** yüksekliğindedir (WCAG / Material minimum 48 dp'nin üzerindedir).

---

## 4. Özgün İkonografi (`K4`)

Tüm simgeler Flutter'ın dahili açık kaynak `Icons` (`MaterialIcons`, Apache-2.0) veya kendi yazdığımız vektör çizimleriyle üretilir; rakip uygulamalardan hiçbir PNG/SVG alınmamıştır.

---

## 5. Faz B4 — 60+ Yaş Kullanılabilirlik Testi Durumu (`UNKNOWN`)

Master Plan B4'te öngörülen 8 kişilik (en az 4'ü 60+ yaş) sesli düşünme (think-aloud) ve SUS anketi saha testi henüz yapılmamıştır (`UNKNOWN`). Uygulama çalışır APK haline getirildikten sonra gerçek kullanıcılarla yürütülmesi planlanmıştır.
