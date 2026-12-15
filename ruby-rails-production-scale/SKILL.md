---
name: ruby-rails-production-scale
title: Production Ruby on Rails, ActiveRecord & Sidekiq Engineering
category: code
weight: 3
summary: Rekayasa produksi Ruby on Rails: ActiveRecord anti-N+1, Strong Migrations, Sidekiq idempotency, Hotwire/Turbo, caching, dan keamanan Brakeman.
triggers: ruby on rails, activerecord, sidekiq, hotwire turbo, rspec rails, strong migrations
---

# Production Ruby on Rails, ActiveRecord & Sidekiq Engineering

Rails bersinar dengan produktivitas luar biasa bila dijaga disiplin terhadap N+1 ActiveRecord, migrasi database yang aman tanpa lock panjang, dan background job yang idempotent.

## 1. ActiveRecord & Migrasi Tanpa Downtime
- Deteksi N+1 sejak development dengan **`strict_loading`** (`config.active_record.strict_loading_by_default = true` atau per relasi) dan gem `bullet`. Gunakan `includes`/`preload`/`eager_load` secara sadar, serta `find_each` untuk iterasi tabel besar.
- Gunakan gem **`strong_migrations`** agar migrasi berbahaya (menambah index tanpa `algorithm: :concurrently`, menambah kolom ber-default volatile, mengubah tipe kolom yang mengunci tabel) otomatis dicegah sebelum menyentuh produksi.
- Gunakan **`select` / `pluck`** saat hanya butuh beberapa kolom ketimbang menginstansiasi ribuan objek ActiveRecord penuh.

## 2. Sidekiq, Concurrency & Security
- **Sidekiq Rules**: Kirim **hanya ID primitif** (bukan objek ActiveRecord ter-serialize) sebagai argumen job, rancang setiap job agar **100% idempotent**, dan pisahkan antrean (`critical`, `default`, `low`) agar antrean bulk email tidak memblokir pengiriman OTP.
- **Keamanan**: Selalu gunakan Strong Parameters (`params.expect(...)` di Rails 8 / `params.require().permit()`), cegah SQL injection dengan placeholder (`where("email = ?", email)` bukan string interpolation), dan jalankan **Brakeman** + **Bundler-Audit** di CI.
- Manfaatkan **Hotwire (Turbo Frames/Streams + Stimulus)** untuk interaktivitas cepat tanpa overhead SPA kompleks, serta Russian Doll fragment caching (`cache @record`) pada view berat.

## 3. Standar Output
- Sertakan model/service/job Rails modern yang rapi, migrasi aman non-blocking, dan spec RSpec/Minitest untuk jalur kritis.
