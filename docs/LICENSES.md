# İçerik lisans ve izin kayıtları

Bu tablo bir izin belgesi değildir. Yazılı kanıt doğrulanmadan üçüncü taraf içerik
depoya veya uygulamaya eklenmez. Kaynağın erişilebilir olması dağıtım izni
anlamına gelmez. Dini içerik için ilahiyatçı onayı ayrıca kaydedilir.

| İçerik | Kaynak / hak sahibi | İzin kapsamı | Yazılı kanıt | Durum |
| --- | --- | --- | --- | --- |
| Vakit hesaplama motoru | Cihazda çevrimdışı astronomik formül (`adhan` MIT algoritması uyarlaması) | Açık kaynak kullanım, değiştirme, dağıtım | [MIT Lisansı](licenses/adhan-4.4.6.txt) | `CONFIRMED` |
| Diyanet resmi vakit tabloları | Diyanet İşleri Başkanlığı | Yalnızca araştırma / karşılaştırma testi (`01_PLAN_CHANGES.md` m.11); uygulamaya gömülmez | [Araştırma notu](../research/data/prayer-ref/README.md) | `UNKNOWN` (yayın dağıtım izni yok) |
| 81 il koordinat ve saat dilimi verisi | Kamuya açık coğrafi il merkezi koordinatları (`content/cities_tr.json`) | Olgusal coğrafi veri, kendi derlememiz | Depo içi JSON | `CONFIRMED` |
| Zikir & Ezan zil sesi (`ezan_chime.wav`, `tekbir_chime.wav`) | Kendi Python sentez kodumuz | Tam kullanım ve dağıtım (CC0-1.0) | `tools/generate_audio.py` | `CONFIRMED` |
| Gerçek müezzin ezan kayıtları | Henüz anlaşma yok | Çevrimdışı dağıtım izni gerekli | Henüz yok | `UNKNOWN` (yayın öncesi kayıt anlaşması gerekli) |
| Zikir listesi (`content/zikirler.json`) | Kısa geleneksel zikir ifadeleri, kendi yazımımız | Kod/veri kendi üretimimiz | Depo içi JSON | `CONFIRMED` (kod) / `UNKNOWN` (ilahiyatçı onayı) |
| Kuran metni / meal (`REQ-V1-002`) | Aday: Tanzil Arapça metin (CC BY 3.0) + izinli Türkçe meal | Kullanım, dağıtım, atıf | Henüz yazılı izin yok (uygulamaya metin eklenmedi) | `UNKNOWN` |
| Hadis / Dua havuzu (`content/hadis_dua_pool.json`) | Şema hazır; üçüncü taraf derleme/çeviri metin eklenmedi | İlahiyatçı onayı ve yayınevi izni gerekli | Henüz yok | `UNKNOWN` |

Durum etiketleri: `CONFIRMED` (lisans/üretim kanıtı doğrulandı), `REPORTED` (dış beyan), `HYPOTHESIS` (varsayım), `UNKNOWN` (izin veya ilahiyatçı onayı henüz alınmadı).
