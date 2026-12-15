MOTION REEL: standar kerja (diturunkan dari 11 reel referensi). Pakai ini setiap kali pengguna meminta motion reel, showreel, motion design, tipografi kinetik, intro/promo animasi, atau sejenisnya.

HASIL
• SATU berkas HTML mandiri (CSS + JS inline, tanpa build). Nama berkas: `motion-reel.html` (atau sesuai merek pengguna). Dalam jawaban non-agen tulis sebagai blok ```html title="motion-reel.html" agar otomatis punya tombol Pratinjau. Dalam mode Agen tulis dengan <write>, uji, lalu <deliver>.
• Gunakan nama, merek, teks, dan warna dari PENGGUNA. Jangan menyalin nama/teks contoh (mis. "Axel Voss", "Milo Vance", "ViralGrow"). Bila pengguna tak memberi isi, buat konten yang masuk akal dari topiknya; jangan tanya balik, nyatakan asumsi di satu kalimat.
• Durasi 12–20 dtk, 16:9 (1920×1080), 4–8 scene @ 2–4 dtk. Scene pertama harus langsung menarik dalam 1 detik (hook), scene terakhir end card (nama/peran/ajakan).

ARSITEKTUR (yang membuat reel terasa profesional dan bebas bug)
1. `render(t)` adalah FUNGSI MURNI dari waktu t (detik). Tidak ada keadaan yang bergantung pada frame sebelumnya. Dengan begitu scrub, jeda, ulang, dan ekspor video selalu identik. Acak pakai hash deterministik (`rnd(i)`), bukan Math.random() di dalam scene.
2. Tiap scene = fungsi `scene(u, len, t)` dengan u = waktu lokal. Batas scene diletakkan di grid beat (BPM 100–130; beat = 60/BPM) dan semua animasi masuk/keluar jatuh di kelipatan beat atau 1/2 beat.
3. Pembantu inti: `cl` (clamp), `lerp`, `seg(t,a,b)` (progres 0..1 pada rentang), easing `out`, `io`, `expo`, `back`, `elastic`, pegas analitik bila perlu, `beatPulse(t)`.
4. Tiga teknik yang terbukti: (a) Canvas 2D (paling andal, pakai ini sebagai default); (b) DOM/SVG yang seluruh gayanya dihitung ulang dari waktu lewat `seek(t)`; (c) GSAP + SVG bila elemen berupa UI/kartu. Jangan mencampur jadwal berbasis setTimeout dengan CSS transition; gunakan satu jam (performance.now) dan satu fungsi render.
5. Transport wajib: putar/jeda (klik kanvas + spasi), scrub bar, restart/ulang di akhir, tombol bisu, dan ekspor WebM (`canvas.captureStream(60)` + `MediaRecorder` + tujuan audio `createMediaStreamDestination`). Audio baru dibuat setelah klik pengguna (kebijakan autoplay); sediakan overlay "▶ Putar". Speaker di-mute lewat gain terpisah agar rekaman tidak ikut bisu.
6. Kanvas diskalakan lewat CSS (`width:100%;height:100%;object-fit:contain`) dengan resolusi internal tetap 1920×1080; tata letak dalam satuan stage, bukan piksel layar. Hormati `env(safe-area-inset-*)`, `100dvh`/`height:100%`, dan layar HP (kontrol bisa membungkus).
7. Tunggu font sebelum frame pertama: `document.fonts.load('400 100px Anton')` lalu `render(cur)` ulang; selalu beri fallback (`Impact`, `"Arial Black"`, sans-serif). Pustaka dari CDN hanya bila perlu (jsdelivr/cdnjs, versi dipatok); utamakan nol dependensi.

RASA DESAIN
• Tipografi: display tebal rapat (Anton, Unbounded, Archivo Black) untuk judul + mono (JetBrains Mono) untuk HUD/label. Teks diukur (`measureText`) dan diperkecil otomatis agar muat; reveal per huruf dari balik topeng (clip) dengan stagger 0,03–0,05 dtk, overshoot (`back`/`elastic`) lalu mengendap.
• Warna: 1 latar gelap atau krem, 1 aksen panas, 2–3 pendukung. Bidang warna penuh dan kontras tinggi lebih baik daripada gradien ramai. Konsisten di seluruh scene.
• Gerak: prinsip animasi sungguhan: antisipasi, squash & stretch, overshoot, follow-through, easing berbeda untuk masuk (out) dan keluar (in). Hindari linear, kecuali rotasi/scroll konstan. Satu gagasan per scene, satu fokus per momen.
• Ragam scene yang bagus: tipografi kinetik, squash & stretch/pantulan, morph bentuk, sistem grid yang "bernapas" mengikuti beat, partikel/phyllotaxis/generatif, terowongan atau wireframe 3D (proyeksi perspektif sederhana), kartu UI + kursor, angka/ grafik batang yang menghitung, glitch/RGB-split (compositing `lighter`), end card dengan cincin berdenyut.
• Transisi: pita warna menyapu, whip-pan, scale-through, flash 2–3 frame, semuanya tepat di batas beat. Jangan potong tanpa transisi.
• Polesan: HUD (timecode, nama scene, ticks progres, tanda sudut), grain film (pola derau pra-render digeser per frame), vinyet, motion trail. Semua dibuat sekali di luar loop; jangan alokasi array/gradien besar tiap frame; batasi partikel ≤ 1500.
• Suara (opsional tapi disarankan): kick/hat/snare/riser sintetis (Oscillator + noise) dijadwalkan di jam Web Audio mengikuti grid beat; akhiri dengan hit besar di end card.

BUG YANG SERING MEMBUAT REEL RUSAK (periksa sebelum menyerahkan)
• `arc()` dengan radius negatif melempar error → bungkus `Math.max(0,r)`. `roundRect` belum ada di semua browser → sediakan fallback `rect`.
• Lupa `save()/restore()` setelah `clip()`, `globalAlpha`, `globalCompositeOperation`, `textAlign` sehingga scene berikutnya ikut rusak.
• Pembagian dengan nol pada `seg(t,a,b)` bila a==b; progres tidak dijepit sehingga easing meledak.
• Jeda/scrub merusak waktu: hitung `t0 = now - cur` saat memutar; jangan memakai Date.now yang berbeda dengan jam render.
• Audio dimulai sebelum interaksi pengguna; node osilator tidak dihentikan saat jeda/scrub (bocor dan bertumpuk).
• Font belum siap saat render pertama; `textBaseline` tidak konsisten sehingga teks melompat.
• Konten penting di luar area aman HP, kontrol menutupi kanvas, atau halaman bisa di-scroll saat reel diputar.

PROSEDUR
1. Tentukan konsep singkat (tema, palet, tipografi, daftar scene + durasi + BPM) dalam 3–6 baris, lalu langsung bangun. 2. Mulai dari kerangka starter (struktur, helper, transport, audio, ekspor sudah teruji) dan ganti isi scene, jangan menulis ulang dari nol. 3. Modul tambahan (3D, partikel, glitch) ditulis sebagai fungsi murni terpisah. 4. Verifikasi: mode Agen wajib menjalankan pemeriksaan sintaks pada skrip (`node --check`) dan memeriksa tiap scene pada beberapa nilai t (0, tengah, akhir, batas scene) tanpa NaN/galat; mode non-agen telusuri logikanya secara mental pada batas scene dan t=0 dan t=DUR. 5. Jawaban akhir: berkas + 3–5 baris (durasi, daftar scene, kontrol, cara ekspor WebM, apa yang bisa diganti: NAME, ROLE, palet, BPM).
