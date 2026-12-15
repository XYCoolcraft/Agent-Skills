---
name: motion-reel
description: "Motion Reel & Showreel HTML (Kanvas, SVG, GSAP, Audio, Ekspor)"
---

# Motion Reel & Showreel HTML (Kanvas, SVG, GSAP, Audio, Ekspor)

# Motion Reel & Showreel Profesional (HTML5 Canvas / SVG / DOM)

Skill ini memandu pembuatan **motion reel / showreel sinematik** berdurasi 10–30 detik yang mulus di 60fps, memiliki kurva gerak berkelas (spring, anticipation, overshoot, easing kustom), transisi antar-adegan yang presisi, serta dukungan opsional audio Web Audio API dan ekspor video.

## 1. Memanfaatkan Folder & Berkas Pendukung
Folder skill ini berisi aset produksi yang WAJIB dipelajari sebelum menulis kode dari nol:
- `playbook.md` — panduan penuh koreografi adegan, ritme beat, palet editorial, dan aturan anti-slop motion.
- `starter.html` — kerangka dasar teruji (timeline deterministik berbasis `t` / seekable clock, rasio 16:9 atau 9:16 responsif, tombol Putar/Ulang/Seek, dan kontrol kualitas).
- `index.json` — katalog ringkasan 11 contoh reel lengkap di `examples/`.
- `examples/01-canvas-scene-functions.html` hingga `examples/11-svg-seek-3d-bars.html` — referensi teknik spesifik: scene functions, beat-grid export, audio synth, hybrid Canvas+SVG, GSAP timeline, pegas fisika, dan 3D bar projection.

## 2. Arsitektur Wajib Motion Reel
1. **Jam Deterministik (Seekable Timeline)**: Jangan pernah memakai `setTimeout` berantai atau `frame++` tanpa `dt`. Seluruh animasi harus berupa fungsi murni `render(t)` dengan `t` dalam detik `[0, DURATION]`, sehingga scrub slider, pause, replay, dan ekspor frame-by-frame selalu identik 100%.
2. **Struktur 5–8 Adegan Berirama**:
   - **Scene 1 (0–2.2s) Hook / Impact**: Tipografi besar muncul dengan masking clip-path atau kinetic split, kontras tinggi, langsung mencuri perhatian.
   - **Scene 2–5 (tengah) Showcase / Story**: Variasikan komposisi (grid editorial → fokus makro → data/statistik kinetik → transisi wipe/iris/zoom). Hindari dua adegan berurutan dengan pola gerak sama.
   - **Scene 6–7 (penutup) Climax & Lockup**: Brand/nama/CTA mengunci rapi dengan settle spring yang tenang dan ruang bernapas.
3. **Easing & Fisika**:
   - Gunakan `easeOutExpo`, `easeInOutQuart`, atau pegas teredam (`spring(t, stiffness, damping)`).
   - Terapkan stagger mikro (40–90ms) antar huruf/elemen, bukan delay lambat yang membosankan.
4. **Kualitas Visual & Tipografi**:
   - Skalakan canvas dengan `window.devicePixelRatio` agar tajam di layar Retina/HP.
   - Batasi palet ke 1 latar gelap/kertas editorial, 1 teks kontras tinggi, dan 1–2 aksen kuat.
   - Tambahkan grain halus atau grid teknis tipis agar tidak terlihat datar.
5. **Kontrol Pemutaran**:
   - Sediakan tombol Play/Pause, Restart, scrubber timeline, indikator waktu `00:00 / 00:15`, dan dukungan tombol Spasi / panah kiri-kanan.
   - Hormati `prefers-reduced-motion` (tampilkan mode ringkas/statis bila aktif).

## 3. Alur Kerja
1. Baca `playbook.md` dan `index.json` di `reference/motion-reel/` untuk memilih teknik yang paling cocok dengan brief pengguna.
2. Salin struktur `starter.html` sebagai fondasi, lalu ubah identitas, palet, jumlah adegan, durasi, dan koreografi sesuai permintaan pengguna (jangan menyalin merek/teks dari contoh).
3. Verifikasi di browser / headless check: pastikan tidak ada `console.error`, canvas merender penuh di rasio 16:9 dan 9:16, dan scrubber bisa melompat ke sembarang waktu `t` tanpa artefak.

## Berkas & Subfolder Pendukung (`reference/motion-reel/`)
- `examples/01-canvas-scene-functions.html`
- `examples/02-canvas-compact.html`
- `examples/03-canvas-design-reel.html`
- `examples/04-canvas-audio.html`
- `examples/05-canvas-beatgrid-export.html`
- `examples/06-canvas-15s-7scenes.html`
- `examples/07-canvas-8scenes-fx.html`
- `examples/08-canvas-svg-hybrid.html`
- `examples/09-gsap-svg-dom.html`
- `examples/10-dom-seek-springs.html`
- `examples/11-svg-seek-3d-bars.html`
- `index.json`
- `playbook.md`
- `starter.html`

