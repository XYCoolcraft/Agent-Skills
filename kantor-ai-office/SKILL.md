---
name: kantor-ai-office
description: "Kantor AI 3D (agen AI bekerja di kantor isometrik)"
---

# Kantor AI 3D (agen AI bekerja di kantor isometrik)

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

## Berkas & Subfolder Pendukung (`reference/kantor-ai-office/`)
- `AGENTS.md`
- `index.html`
- `package.json`
- `README.md`
- `scripts/rekam.mjs`
- `scripts/test.mjs`
- `src/App.tsx`
- `src/config.ts`
- `src/gaya/alat.ts`
- `src/gaya/angkringan.ts`
- `src/gaya/asli.ts`
- `src/gaya/bakso.ts`
- `src/gaya/clay.ts`
- `src/gaya/daftar.ts`
- `src/gaya/diorama.ts`
- `src/gaya/felt.ts`
- `src/gaya/gedung30.ts`
- `src/gaya/hologram.ts`
- `src/gaya/index.ts`
- `src/gaya/kakilima.ts`
- `src/gaya/kayu.ts`
- `src/gaya/menara.ts`
- `src/gaya/pecellele.ts`
- `src/gaya/pulau.ts`
- `src/gaya/stickman.ts`
- `src/gaya/taman.ts`
- `src/gaya/tipe.ts`
- `src/gaya/toko.ts`
- `src/gaya/vinyl.ts`
- `src/gaya/voxel.ts`
- `src/laporan.json`
- `src/main.tsx`
- `src/office.ts`
- `src/OfficeScene.tsx`
- `src/styles.css`
- `tsconfig.json`
- `vite.config.ts`

