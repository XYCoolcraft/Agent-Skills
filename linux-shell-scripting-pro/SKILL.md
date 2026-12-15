---
name: linux-shell-scripting-pro
title: Production Linux Shell Scripting (Bash/POSIX)
category: ops
weight: 3
summary: Penulisan skrip Bash dan POSIX shell kelas produksi: strict mode, trap cleanup, quoting aman, argumen CLI, dan pipeline awk/sed/jq.
triggers: bash script, shell script, .sh, shellcheck, awk sed, cron script, automasi bash
---

# Production Linux Shell Scripting (Bash/POSIX)

Skrip shell yang ceroboh bisa menghapus direktori salah saat variabel kosong atau diam-diam melanjutkan eksekusi setelah perintah gagal. Tulis setiap skrip dengan standar produksi setara kode aplikasi.

## 1. Header Wajib & Strict Mode
- Gunakan `#!/usr/bin/env bash` (atau `#!/bin/sh` jika benar-benar POSIX portable).
- Aktifkan strict mode di baris awal:
  ```bash
  set -Eeuo pipefail
  IFS=$'
	'
  ```
- Pasang `trap` untuk membersihkan file temporer (`mktemp`) dan melaporkan baris kegagalan:
  ```bash
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' EXIT
  ```

## 2. Keamanan Quoting & Pencegahan Bencana
- **Selalu quote setiap ekspansi variabel**: `"$var"`, `"${arr[@]}"`, `"$(cmd)"`—tanpa pengecualian kecuali memang sengaja melakukan word-splitting.
- **Jangan parsing output `ls`**: Gunakan globbing (`for f in ./*.log; do [ -e "$f" ] || continue; ...`) atau `find ... -print0 | while IFS= read -r -d '' f; do ...`.
- **Aman terhadap filename aneh**: Gunakan `--` sebelum argumen file (`rm -rf -- "$target"`, `grep -- "$pattern" "$file"`), dan validasi variabel non-kosong sebelum operasi destruktif (`: "${TARGET_DIR:?TARGET_DIR is required}"`).
- **Hindari `eval`** dan jangan merakit JSON dengan string concatenation—selalu gunakan `jq --arg k "$v" ...`.

## 3. Struktur Skrip yang Maintainable
- Pisahkan logika ke fungsi-fungsi kecil dengan variabel `local`, sediakan fungsi `usage()` (`-h`/`--help`), dan parse flag memakai `while [[ $# -gt 0 ]]` atau `getopts`.
- Tulis log diagnostik ke `stderr` (`>&2`) dan output data murni ke `stdout` agar skrip bisa di-pipe ke alat lain.
- Gunakan `flock` pada skrip cron agar eksekusi tidak saling tumpang tindih (*overlapping cron runs*).
- Pastikan seluruh skrip bersih dari peringatan **ShellCheck** (`SC2086`, `SC2155`, `SC2046`, dll.).

## 4. Standar Output
- Berikan skrip utuh siap jalan, cara membuat executable (`chmod +x`), contoh pemakaian (`--dry-run` bila destruktif), dan catatan dependensi minimal (`jq`, `curl`, `flock`).
