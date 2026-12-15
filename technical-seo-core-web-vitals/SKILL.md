---
name: technical-seo-core-web-vitals
title: Technical SEO Engineering & Core Web Vitals
category: code
weight: 4
summary: Rekayasa SEO teknis mendalam: crawlability, JS rendering/SSR, canonicalization, hreflang, schema JSON-LD rich results, dan optimasi LCP/INP/CLS.
triggers: technical seo, core web vitals, lcp inp cls, crawl budget, canonical seo, schema json-ld, robots sitemap seo
---

# Technical SEO Engineering & Core Web Vitals

SEO teknis memastikan mesin pencari bisa menemukan (*Crawl*), merender (*Render*), memahami (*Index*), dan menilai halaman sebagai cepat serta relevan (*Rank*). Satu kesalahan `robots.txt` atau `canonical` bisa menghilangkan 100% trafik organik dalam semalam.

## 1. Crawlability, Rendering & Index Hygiene
- **`robots.txt` Tidak Boleh Memblokir Aset Render**: Selalu izinkan `/css/`, `/js/`, `/icons/`, gambar, dan font agar Googlebot dapat merender halaman utuh (jangan taruh `Disallow: /` tanpa `Allow:` aset sebelum itu!).
- **SSR / SSG untuk Halaman Publik**: Jangan andalkan Client-Side Rendering (CSR) murni untuk konten SEO utama; pastikan `<title>`, `<meta description>` (120–158 karakter), `<h1>`, konten inti, `canonical`, dan JSON-LD sudah hadir pada respons HTML pertama (`curl -s URL`).
- **Canonical, Redirect & Faceted URL**: Hindari rantai redirect (`301 → 301 → 200`), selesaikan duplikasi `www` vs non-`www` & trailing slash dengan 1 hop `301`, dan cegah *crawl trap* dari parameter filter/sort (`?sort=price&color=red`) menggunakan canonical + `noindex` / aturan parameter yang konsisten.
- **XML Sitemap & Internal Linking**: Sitemap hanya berisi URL kanonik berstatus `200 OK` yang indexable (nol URL `301`, `404`, atau `noindex`), dengan `<lastmod>` akurat yang hanya berubah saat konten substansial berubah.

## 2. Core Web Vitals (Target Hijau di Field CrUX p75)
- **LCP (<= 2.5s)**: Preload gambar hero (`fetchpriority="high"`), **jangan** pasang `loading="lazy"` pada gambar hero above-the-fold, optimalkan TTFB server/CDN, dan gunakan format AVIF/WebP berdimensi tepat.
- **INP (<= 200ms)**: Pecah long task JS (> 50ms), hindari hydration raksasa yang memblokir input, dan tunda skrip pihak ketiga non-kritis.
- **CLS (<= 0.1)**: Selalu set `width` & `height` (atau `aspect-ratio`) pada setiap `<img>`/`<iframe>`/slot iklan, dan gunakan `font-display: swap` + fallback metric matching.

## 3. Standar Output
- Berikan temuan audit berprioritas (*Critical / High / Medium*), potongan kode perbaikan konkret (HTML/JSON-LD/Nginx/Next.js), dan perintah verifikasi CLI (`curl`, Lighthouse, Rich Results).
