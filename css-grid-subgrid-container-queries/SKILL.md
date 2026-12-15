---
name: css-grid-subgrid-container-queries
title: CSS Grid, Subgrid & Container Queries Engineering
category: code
weight: 3
summary: Arsitektur layout CSS modern menggunakan Grid tracks, Subgrid alignment lintas kartu, Container Queries (@container), dan unit cqi/cqh.
triggers: css subgrid, container query, container queries, @container, grid-template-columns, cqi unit, intrinsic layout, css grid alignment
---
# CSS Grid, Subgrid & Container Queries Engineering

Bangun sistem layout adaptif yang benar-benar *component-driven* tanpa bergantung pada media query viewport yang rapuh atau kalkulasi tinggi JavaScript.

## 1. Intrinsic CSS Grid & Subgrid Lintas Kartu
- **Intrinsic Sizing tanpa Breakpoint**: gunakan `grid-template-columns: repeat(auto-fit, minmax(min(100%, 280px), 1fr))` agar kartu tidak pernah meluap (*overflow*) pada layar sempit < 280px. Bungkus `min(100%, ...)` wajib ada untuk mencegah horizontal scroll di perangkat 320px.
- **Subgrid untuk Penyelarasan Konten Kartu**: saat deretan kartu memiliki judul 1 baris vs 3 baris dan tombol aksi di bawah, gunakan `subgrid` agar header, deskripsi, dan footer tiap kartu sejajar sempurna secara vertikal:
```css
.card-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 300px), 1fr));
  gap: 1.5rem;
}
.card {
  display: grid;
  grid-row: span 3;
  grid-template-rows: subgrid;
  row-gap: 0.75rem;
}
```
- **Named Grid Lines & Areas**: gunakan `grid-template-areas` untuk macro-layout (sidebar, topbar, main, aside) dan garis bernama (`[full-start] ... [content-start] ... [content-end] ... [full-end]`) untuk pola *full-bleed* artikel di dalam kolom teks terpusat.

## 2. Container Queries (`@container`) & Style Queries
- **Deklarasi Containment yang Benar**: selalu pakai `container-type: inline-size` (BUKAN `size` kecuali tinggi kontainer eksplisit), karena `container-type: size` memutus kontribusi tinggi anak sehingga elemen bisa runtuh menjadi `height: 0`.
- **Named Containers**: beri nama eksplisit (`container: card / inline-size;`) agar nested component bisa menanyakan kontainer spesifik tanpa tertimpa wrapper terdekat:
```css
.widget-shell {
  container: widget / inline-size;
}
@container widget (inline-size >= 420px) {
  .widget-body {
    display: grid;
    grid-template-columns: 160px 1fr;
    gap: 1rem;
  }
}
```
- **Container Query Units**: gunakan `cqi` (inline size) dan `cqb` (block size) untuk tipografi komponen yang skalabel (`font-size: clamp(0.95rem, 3.2cqi, 1.35rem)`), sehingga komponen yang sama tetap proporsional saat ditaruh di sidebar sempit maupun hero lebar.

## 3. Edge Cases, Failure Modes & Safeguards
- **Min-Content Blowout di Grid**: item grid secara default memiliki `min-width: auto`; teks panjang atau `<pre>` di dalam kolom `1fr` akan memaksa track melebar keluar viewport. Solusi: gunakan `minmax(0, 1fr)` pada track atau `min-inline-size: 0` pada item grid.
- **Sticky Inside Grid**: elemen `position: sticky` di dalam grid item yang default-nya `align-self: stretch` tidak akan menempel saat scroll. Wajib set `align-self: start` pada elemen sticky tersebut.
- **Containment Stacking Context**: `container-type: inline-size` menciptakan stacking context baru dan containing block untuk `position: fixed`. Jangan pasang `container-type` pada elemen yang membungkus modal `position: fixed` tanpa portal/Popover API.

## 4. Standar Output
- Sertakan CSS murni siap pakai dengan *logical properties* (`inline-size`, `margin-block`, `padding-inline`) agar otomatis siap RTL.
- Berikan fallback `@supports not (grid-template-rows: subgrid)` hanya bila target browser lawas diminta eksplisit.
- Verifikasi tidak ada horizontal overflow pada lebar kontainer 240px, 480px, dan 1200px.
