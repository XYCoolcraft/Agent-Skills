---
name: git-workflow
title: Git & kolaborasi kode
category: code
weight: 1
summary: Branch, commit bermakna, rebase vs merge, resolusi konflik, pemulihan, .gitignore.
triggers: git, github, gitlab, commit, branch, merge conflict, konflik merge, rebase, pull request, git push, git pull, repository, repo, gitignore, git revert, git reset, upload ke github
---
# Git Workflow & Kolaborasi Kode yang Aman

Kelola riwayat kode secara bersih, mudah ditelusuri, dan aman dari kehilangan pekerjaan.

## 1. Branching & Commit Bermakna
- Jaga branch `main` selalu dalam keadaan dapat di-deploy (lulus build & tes).
- Buat branch pendek dengan nama deskriptif: `feat/invidious-fallback`, `fix/skill-subfolder-loader`, `chore/upgrade-deps`.
- **Conventional Commits** yang atomik (1 commit = 1 perubahan logis):
  - `feat(ytdl): tambah fallback Invidious saat SVTB gagal`
  - `fix(skills): pindai subfolder rekursif dan muat dokumen md bersarang`
  - Jelaskan *mengapa* di body commit bila keputusan tidak jelas dari diff.

## 2. Sinkronisasi, Rebase vs Merge & Resolusi Konflik
- Sebelum membuka PR: tarik perubahan terbaru `git fetch origin` lalu `git rebase origin/main` (khusus branch lokal pribadi; **jangan pernah rebase branch bersama yang sudah dipakai orang lain**).
- Gunakan `git push --force-with-lease` (bukan `--force`) bila harus memperbarui branch PR setelah rebase.
- Saat konflik merge: pahami intent kedua sisi (`<<<<<<<`, `=======`, `>>>>>>>`), gabungkan secara sadar, jalankan tes sebelum `git add` & `git rebase --continue` / `git commit`.

## 3. Keamanan & Pemulihan Kesalahan
- **`.gitignore` wajib sejak commit pertama**: abaikan `.env`, `*.pem`, `*.key`, `node_modules/`, `__pycache__/`, `dist/`, `.DS_Store`, dan berkas log/db lokal.
- **Membatalkan perubahan dengan aman**:
  - Belum commit: `git restore <file>` atau `git stash push -m "catatan"`.
  - Sudah commit lokal (belum push): `git reset --soft HEAD~1` (kode tetap di staging).
  - Sudah di-push ke `main`/branch bersama: gunakan `git revert <sha>` (aman, tidak menulis ulang sejarah).
  - Salah reset/hapus branch: selamatkan commit dari `git reflog` sebelum 30 hari!
- Jika rahasia/API key terlanjur masuk commit publik: **segera rotasi/cabut kunci tersebut terlebih dahulu**, baru bersihkan sejarah dengan `git filter-repo`.
