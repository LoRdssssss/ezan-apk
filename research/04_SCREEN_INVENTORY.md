# A3 — Ekran Envanteri ve Bilgi Mimarisi Girdisi (`research/04_SCREEN_INVENTORY.md`)

Bu belge, Master Plan Bölüm 5 A3 çerçevesinde rakip uygulamaların ekran gözlem durumunu ve bizim uygulamamız için çıkarılan ekran ağacı ilkelerini belgeler.

Durum etiketleri: `CONFIRMED`, `REPORTED`, `HYPOTHESIS`, `UNKNOWN`.

---

## 1. Rakip Cihaz İçi Ekran Envanteri Durumu (`UNKNOWN`)

Fiziksel test cihazları (`Xiaomi / Samsung`) USB üzerinden bağlı olmadığı ve üçüncü taraf rakip APK'ları emülatörde/cihazda kurulup Maestro ile gezilmediği için rakip uygulamaların iç ekran görüntüleri, `uiautomator dump` XML ağaçları ve dokunuş sayıları bu oturumda **toplanmamıştır** (`UNKNOWN`).

- Master Plan K7 kuralı gereği ulaşılmayan rakip ekranları tahminle doldurulmamıştır.
- Rakip arayüzlerine ilişkin yalnızca kamuya açık Google Play açıklamaları ve `03_REVIEW_MINING.md` (n = 23.991 yorum; `U` kategorisi %3,0 ve `R` kategorisi %50,1) bulguları kullanılmıştır (`REPORTED`).

---

## 2. Pazar Bulgularından Çıkarılan Ekran Mimarisi İlkeleri (`HYPOTHESIS`)

`03_REVIEW_MINING.md` verilerine göre kullanıcılar özellikle "sade arayüz" (1.458 övgü) özelliğini öne çıkarırken; reklam açılır pencereleri (`R`: %50,1) ve karmaşık/küçük yazılı ekranlardan (`U`: %3,0) şikâyet etmektedir. Bu nedenle kendi ekran ağacımız ("Ana ekran tek soru" ilkesi) şu yapıda tasarlanmıştır:

1. **Ana Ekran (Vakitler — 0 dokunuş):**
   - Tek bir odak sorusu: *"Şu anki vakit ne ve sonraki vakte ne kadar kaldı?"*
   - Büyük geri sayım sayacı + 6 günlük vakit kartı (İmsak, Güneş, Öğle, İkindi, Akşam, Yatsı) + kerahat uyarısı + 1 dokunuşla "Basit Mod" ve "Alarm Sağlığı" rozeti.
   - Alt / hızlı erişim düğmeleri (56 dp hedef): İmsakiye, Kıble, Zikir & Dua, Ayarlar.
2. **İmsakiye (1 dokunuş):** 30 günlük / Ramazan / Hicri ve Dini Günler takvimi, tamamen çevrimdışı.
3. **Kıble (1 dokunuş):** Manyetometre pusulası + kalibrasyon uyarısı + sensörsüz cihazlar için derece/açı yedeği.
4. **Zikir, Esma ve Dualar (1 dokunuş):** Kalıcı sayaç (Zikirmatik), Esma-ül Hüsna ve İlahiyatçı onayı işaretli içerik alanı.
5. **Alarm & Bildirim Sağlığı (1 dokunuş):** Vakit bazlı ezan/sessiz/ön hatırlatma ayarı, "+10 sn Test Alarmı", Android kesin alarm & pil optimizasyonu sihirbazı, iOS motor/kalan gün göstergesi.
6. **Basit Mod + Kilit (1 dokunuş):** 60+ yaş için yüksek kontrast, dev punto, yalnızca vakit + geri sayım + tek tuşla test/ayar kilidi.
