---
name: php-laravel-production-scale
title: Production PHP 8.3+ & Laravel Scaling Engineering
category: code
weight: 3
summary: Skala produksi Laravel modern: Eloquent anti-N+1, Queue & Horizon idempotency, Laravel Octane safety, Policies/FormRequest, dan optimasi caching.
triggers: laravel, eloquent, laravel octane, laravel horizon, php 8, artisan queue, blade livewire
---

# Production PHP 8.3+ & Laravel Scaling Engineering

Laravel memungkinkan pengembangan super cepat, tetapi aplikasi produksi akan melambat drastis jika N+1 Eloquent dibiarkan, pekerjaan berat dijalankan sinkron di HTTP request, atau state bocor saat memakai Laravel Octane.

## 1. Eloquent Performance & Strict Mode
- Aktifkan **`Model::shouldBeStrict(!app()->isProduction())`** di `AppServiceProvider::boot()`! Satu baris ini langsung menangkap **N+1 lazy loading**, silent discarding attributes, dan akses atribut tidak ada saat development.
- Gunakan eager loading selektif (`with(['user:id,name', 'items:id,order_id,price'])`), `chunkById()` / `lazyById()` untuk memproses jutaan baris tanpa kehabisan RAM, dan `DB::transaction()` dengan `lockForUpdate()` untuk mutasi finansial/stok.
- **Keamanan & Struktur**: Validasi di `FormRequest`, otorisasi eksplisit di `Policy`/`Gate`, jangan pernah gunakan `$request->all()` ke `Model::create()`—selalu `$request->validated()`.

## 2. Queue, Horizon & Octane Production Safety
- Pindahkan pengiriman email, webhook, export PDF/Excel, dan pemanggilan API eksternal ke **Redis Queue + Laravel Horizon** dengan `$tries`, `$backoff`, `ShouldBeUnique`, dan `failed_jobs` monitoring.
- **Aturan Laravel Octane (Swoole/FrankenPHP)**: Container berjalan persisten lintas request—jangan pernah menyimpan state user di properti `static` atau singleton service, atau data User A akan bocor ke User B!
- **Deploy Produksi Wajib**: Jalankan `php artisan optimize` (config, route, view, event cache), `composer install --no-dev --optimize-autoloader`, `opcache.enable=1` + `opcache.validate_timestamps=0`, serta `php artisan queue:restart`.

## 3. Standar Output
- Berikan kode Laravel 11/12 idiomatis (typed properties, FormRequest, Policy, Action/Service class ramping, Job idempotent) dan checklist deploy zero-downtime.
