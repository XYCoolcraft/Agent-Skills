---
name: canvas-2d-games
title: Game 2D di Canvas/HTML
category: design
weight: 3
summary: Game loop, fisika sederhana, tabrakan, input sentuh+keyboard, suara, state, penyimpanan skor.
triggers: game, gim, game 2d, canvas game, platformer, flappy, snake, tetris, puzzle game, game sederhana, arcade, shooter, game html, buat game, bikin game, permainan, tower defense, endless runner
---
# Pengembangan Game 2D HTML5 Canvas (Halus, Responsif & Seru Dimainkan)

Bangun game 2D HTML5 Canvas yang langsung asyik dimainkan di desktop maupun HP—dengan *game feel* ("juice") yang terasa hidup, fisika deterministik, kontrol sentuh + keyboard, dan audio sintetis Web Audio tanpa aset eksternal yang rentan rusak.

## 1. Arsitektur Inti Game Loop (Fixed Timestep)
- Gunakan `requestAnimationFrame` dengan clamping `dt = Math.min((now - last) / 1000, 0.05)` agar tab yang sempat tidak aktif tidak menyebabkan karakter menembus tembok (*tunneling*).
- Untuk fisika presisi (platformer, arcade), gunakan *fixed timestep accumulator* (`STEP = 1 / 60`) agar gravitasi, lompatan, dan kecepatan identik di layar 60Hz, 120Hz, maupun 144Hz.
- **State Machine eksplisit**: `MENU → PLAYING → PAUSED → GAMEOVER` (plus transisi halus). Pastikan fungsi `resetGame()` membersihkan seluruh array peluru, musuh, partikel, timer, dan skor secara tuntas.

## 2. Kanvas Tajam, Kontrol Desktop & Mobile
- Skalakan canvas dengan `devicePixelRatio` dan sistem koordinat logis tetap (mis. `800×450` atau `420×740`) dengan letterboxing rapi agar gameplay adil di semua rasio layar.
- **Keyboard**: lacak tombol aktif via `Set` (`keydown`/`keyup`), panggil `e.preventDefault()` untuk panah/Spasi agar halaman tidak ikut scroll, dan dukung `WASD` + Panah + `P`/`Escape` untuk pause.
- **Sentuh (Mobile)**: wajib tambahkan kontrol sentuh ergonomis (`touch-action: none` di CSS canvas) — tap/swipe untuk arcade, atau D-pad/tombol aksi transparan di layar HP untuk platformer/shooter.

## 3. Game Feel ("Juice") & Audio Sintetis
- **Platformer**: terapkan *coyote time* (80–110ms setelah meninggalkan tepi), *jump buffering* (100ms sebelum mendarat), dan *variable jump height* (lepas tombol lebih cepat → lompatan pendek).
- **Umpan balik visual**: *hit-stop* singkat (30–60ms), *screen shake* teredam saat tabrakan/ledakan, partikel percikan, teks skor melayang (`+10`), dan flash putih singkat pada musuh saat terkena serangan.
- **Audio Web Audio API**: buat modul `sfx` mini (lompat = pitch sweep naik, koin = 2 nada harmonis, ledakan = filtered white noise, game over = arpeggio turun) yang di-unlock pada klik/sentuhan pertama, lengkap dengan tombol Mute.

## 4. Tabrakan, Kesulitan Progresif & Persistensi
- Berikan hitbox sedikit lebih kecil (*forgiving hitbox*, ~80–85% ukuran visual) pada pemain agar tabrakan terasa adil, bukan curang.
- Tingkatkan tantangan secara bertahap seiring skor/waktu (kecepatan, pola rintangan, variasi musuh) namun tetap memiliki batas atas yang manusiawi.
- Simpan `highScore` di `localStorage` dalam blok `try/catch` (aman di mode incognito/sandbox).

## 5. Daftar Periksa Pengujian
- [ ] Game dapat dimulai, dijeda, kalah, dan diulang berkali-kali tanpa kebocoran objek atau kecepatan ganda.
- [ ] Kontrol keyboard dan sentuh sama-sama responsif; tidak ada scroll halaman tak sengaja.
- [ ] Skor tertinggi tersimpan, audio bisa dimatikan, dan tidak ada `console.error`.
