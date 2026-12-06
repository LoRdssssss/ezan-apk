# Statik İçerik Üreticisi (`server/`)

Uygulamanın sunucusuz, ücretsiz ve gizlilik dostu statik içerik güncelleme katmanı (`00_MASTER_PLAN.md` Bölüm 8.1).

- `build_static_content.mjs`: `content/` altındaki JSON dosyalarının şema doğrulamasını (81 il kontrolü dahil) yapar ve SHA-256 doğrulama özetli `server/dist/manifest.json` çıktısını üretir.
- Çalıştırma: `node server/build_static_content.mjs`
