---
name: browser-automation-anti-bot-ethical
title: Resilient Web Automation & Ethical Data Collection
category: code
weight: 3
summary: Arsitektur automasi browser dan pengumpulan data web yang tangguh, sopan, dan patuh aturan: API-first interception, Playwright queue, robots.txt, dan deduplikasi.
triggers: scraping etis, resilient scraper, crawl queue, playwright crawler, crawlee, robots txt scraping, ekstraksi data web
---

# Resilient Web Automation & Ethical Data Collection

Automasi web yang serius mengutamakan stabilitas, efisiensi biaya, dan kepatuhan hukum/etika—bukan memaksa membuka 50 tab Chromium berat ketika data sebenarnya tersedia lewat endpoint JSON publik atau feed terstruktur.

## 1. Hirarki Pengambilan Data (Ringan ke Berat)
1. **Official API / RSS / Sitemap / Open Data**: Selalu cek terlebih dahulu (100x lebih cepat, stabil, dan legal).
2. **HTTP + HTML/JSON Extraction (`fetch`/`httpx` + `cheerio`/`selectolax`)**: Banyak situs modern menanamkan data lengkap di `<script id="__NEXT_DATA__">`, JSON-LD (`application/ld+json`), atau endpoint GraphQL/REST internal publik.
3. **Headless Browser (Playwright / Crawlee)**: Gunakan hanya untuk halaman yang benar-benar membutuhkan eksekusi JS penuh. Blokir resource berat yang tidak perlu (`image`, `media`, `font`, analytics tracker) lewat `page.route()` untuk memangkas bandwidth dan RAM 70%.

## 2. Etika, Kepatuhan & Sopan Santun Jaringan
- Hormati `robots.txt`, Terms of Service situs, dan batas laju (*rate limiting* + concurrency rendah per domain + jitter). Jangan membebani server target seperti DDoS.
- Pasang `User-Agent` yang jujur dan transparan. Jangan mengumpulkan data pribadi sensitif (PII) tanpa dasar hukum atau mencoba membobol halaman ber-paywall/autentikasi milik orang lain.

## 3. Arsitektur Crawler Tangguh (Production-Grade)
- Pisahkan **URL Frontier / Queue** (persistent SQLite/Redis agar bisa resume bila crash), **Fetcher**, **Parser tervalidasi (Zod/Pydantic)**, dan **Deduplication Store** (hash URL kanonik + content hash).
- Terapkan *circuit breaker* per domain jika menerima `429` atau `503` beruntun, serta simpan snapshot HTML mentah pada error parsing agar selector bisa diperbaiki tanpa re-crawl seluruh situs.

## 4. Standar Output
- Berikan arsitektur crawler modular (dengan rate limit, retry backoff, validasi skema, dan resume state) serta peringatan kepatuhan yang jelas.
