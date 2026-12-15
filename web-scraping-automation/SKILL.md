---
name: web-scraping-automation
title: Web Scraping & Otomasi Browser (Playwright/Cheerio/Scrapy)
category: code
weight: 2
summary: Memilih HTTP vs browser headless, selector tahan perubahan, rate-limiting, retry, parsing bersih, etika.
triggers: web scraping, scraping, scraper, crawler, playwright, puppeteer, beautifulsoup, scrapy, cheerio, selenium, otomasi browser, ambil data web
---
# Web Scraping & Otomasi Browser yang Andal dan Etis

Ekstrak data web secara cepat, stabil terhadap perubahan tampilan kecil, dan sopan terhadap server target.

## 1. Pilih Alat Paling Ringan yang Cukup
1. Cek dulu apakah situs memuat data lewat **JSON API internal** (XHR/Fetch di tab Network) atau embedded JSON (`__NEXT_DATA__`, `application/ld+json`) — jauh lebih cepat, murah, dan stabil daripada merender browser penuh!
2. HTML statis → HTTP client + parser HTML (`Cheerio`, `BeautifulSoup`/`lxml`, `Scrapy`).
3. SPA / interaksi dinamis → **Playwright** (blokir gambar/font/tracker via `page.route` agar 3–5× lebih cepat).

## 2. Ketahanan, Kebersihan Data & Etika
- **Selector tangguh**: prioritaskan `data-testid`, atribut semantik (`aria-label`, `role`), atau struktur teks stabil—hindari class CSS acak hasil hash (`css-1a2b3c4`).
- **Sopan & Stabil**: hormati `robots.txt` dan ToS situs, terapkan *concurrency limit*, *rate limiting* (jeda acak sopan), timeout eksplisit, serta *retry exponential backoff* pada HTTP 429/5xx.
- **Pipeline output**: validasi skema tiap item, deduplikasi berbasis ID/URL kanonis, simpan bertahap (*JSONL* / SQLite) agar tidak kehilangan seluruh hasil bila terputus di tengah jalan.
