---
name: kantor-ai-office
title: Kantor AI 3D (agen AI bekerja di kantor isometrik)
category: media
weight: 4
summary: Kantor 3D isometrik berisi agen AI (riset/admin/konten) yang jadwal, tugas, dan laporannya sesuai bisnis pengguna; dasar dunia City Ai.
triggers: kantor ai, kantor 3d, kantor agen, ai office, office 3d, agen ai kantor, dashboard agen 3d, kantor virtual, visualisasi agen, /kantor[^.!?\n]*?(ai|agen|3d)/i, /(buat|bikin)[^.!?\n]*?kantor/i
---
# Kantor AI 3 Agen — kantor isometrik 3D untuk agen AI

Tujuan: dalam satu sesi pengguna punya kantor 3D (React + Three.js, bentuk sederhana tanpa model luar, ringan di HP) berisi 3 agen yang nama, tugas, jadwal, dan laporannya sesuai bisnisnya; bisa dibuka di browser dan direkam jadi video. Template MIT ada di `reference/kantor-ai-office/` (salin ke folder kerja; tidak perlu `git clone`).

## 0. Tanya dulu (maksimal 4 pertanyaan, sekaligus; bila pengguna "terserah" pakai preset dan lanjut)
1. Nama kantor/bisnis. 2. Bidang usaha. 3. Nama 3 agen. 4. Gaya 3D (default `asli`). Gaya tersedia di `src/gaya/`: asli, clay, voxel, hologram, angkringan, bakso, felt, kayu, pulau, stickman, taman, toko, vinyl, menara, gedung30, kakilima, pecellele, diorama.

## 1. Siapkan
```bash
cp -r reference/kantor-ai-office kantor-ai && cd kantor-ai && npm install    # Node 18+
```
## 2. Ubah ke 3 agen (HANYA `src/config.ts` dan `src/laporan.json`)
| Ruangan (key) | Label | Agen | Tugas |
|---|---|---|---|
| `bizdev` | Riset | Rani — `riset` | cari peluang, tren, kompetitor, rangkum 3 temuan |
| `keuangan` | Admin | Dimas — `admin` | rapikan inbox, draf invoice/balasan |
| `studio` | Konten | Laras — `konten` | 3 ide konten, draf caption, brief desain |
```ts
export const AGEN: Agen[] = [
  { key: 'riset', nama: 'Rani', tugas: 'Cari peluang', ruang: 'bizdev', warna: '#e4572e', x: -4.4, z: -0.2 },
  { key: 'admin', nama: 'Dimas', tugas: 'Email & dokumen', ruang: 'keuangan', warna: '#f2b134', x: 0.1, z: -0.2 },
  { key: 'konten', nama: 'Laras', tugas: 'Ide & desain', ruang: 'studio', warna: '#3a86ff', x: 4.5, z: -0.2 },
];
```
Ganti `label` di `RUANGAN` (key tetap); di `JADWAL` ganti key agen lama dengan `riset`/`admin`/`konten` dan hapus baris agen yang tidak ada (baris `agen:'*'` biarkan); `src/laporan.json` tepat 3 kunci dengan `ringkasan`, `menunggu`, `mendesak`, `angka`; isi `KANTOR.nama`, `KANTOR.subjudul`, `GAYA`.
## 3. Cek
`npm test && npm run build`, lalu `npm run dev` (`?timelapse=1` = satu hari dipercepat). Pastikan 3 agen tampil, tidak ada meja bertumpuk, gelembung laporan terbaca. Bila tes menyebut nama agen lama, sesuaikan tesnya — jangan menghapus tes.
## 4. Sambungkan agen asli (opsional)
Agen sungguhan (cron, n8n, skrip) cukup menulis ulang `src/laporan.json` tiap selesai kerja dengan format sama. Rekam video: `npm run rekam -- kantor.mp4` (set `TAMPIL_PEMILIH_GAYA = false` dulu).
## Aturan
Jangan menulis nominal uang/nomor rekening/data pribadi di `laporan.json` bila video dibagikan; jangan menambah teks atau klaim di layar yang tidak diminta; bentuk 3D tetap sederhana, tanpa aset luar. Selesai = tes lulus, build sukses, dan sudah dilihat di browser.
Logika inti (`src/office.ts`): `agentDoing(key, hari, jam)` menentukan siapa sedang apa (kerja/laporan/belajar/siaga/pulang) dari `JADWAL`; `officeDesks()` menggabungkannya dengan `laporan.json`. Pola yang sama dipakai dunia **City Ai**.
