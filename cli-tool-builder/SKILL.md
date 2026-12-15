---
name: cli-tool-builder
title: Membangun alat CLI
category: code
weight: 2
summary: Argumen, subperintah, bantuan, kode keluar, stdin/stdout, warna, instalasi.
triggers: cli, command line, command-line, terminal tool, alat baris perintah, script bash, shell script, argparse, commander, npm bin, perintah terminal, buat cli, buat script
---
# Membangun Alat Baris Perintah (CLI) Berstandar Produksi

Rancang CLI (Node.js, Python, Bash, Go, atau Rust) yang mengikuti konvensi UNIX/POSIX, nyaman untuk manusia, sekaligus bersih untuk di-pipe ke skrip otomasi.

## 1. Desain Argumen, Subperintah & Bantuan
- Ikuti pola `nama-alat <subperintah> [argumen] [opsi]`, selalu dukung `-h/--help` dan `-V/--version`.
- Gunakan parser baku bahasa (Node: `util.parseArgs` bawaan Node 18+ atau `commander`; Python: `argparse`/`click`/`typer`; Bash: `getopts` + `set -euo pipefail`).
- Sediakan pesan bantuan yang langsung menampilkan **2–3 contoh perintah nyata**, bukan hanya daftar flag kering.
- Validasi semua input di awal: jika argumen wajib hilang atau tidak valid, cetak pesan error yang jelas + saran perbaikan ke `stderr` dan keluar dengan kode `2`.

## 2. Disiplin `stdout`, `stderr`, Exit Code & Interaktivitas
- **`stdout`**: khusus untuk output utama/data (agar aman di-pipe ke `jq`, `grep`, atau file).
- **`stderr`**: khusus untuk log progres, spinner, peringatan, dan pesan error.
- **Mode mesin (`--json` & `--quiet`)**: sediakan flag `--json` untuk keluaran terstruktur dan matikan warna ANSI otomatis saat `!process.stdout.isTTY` atau environment variable `NO_COLOR` diset.
- **Exit code konsisten**: `0` sukses, `1` galat umum/runtime, `2` kesalahan penggunaan/argumen, `130` dihentikan pengguna (`SIGINT` / Ctrl+C).
- Tangani `SIGINT`/`SIGTERM` dengan bersih (bersihkan berkas sementara, kembalikan kursor terminal bila disembunyikan).
- Dukung pembacaan dari `stdin` (mis. argumen `-` atau saat `!stdin.isTTY`) agar menyatu dengan pipeline UNIX.

## 3. Keamanan & Portabilitas
- Di Bash: selalu mulai dengan `#!/usr/bin/env bash` dan `set -euo pipefail`, kutip semua variabel (`"$var"`), dan gunakan `mktemp` + `trap cleanup EXIT` untuk file sementara.
- Di Node/Python: jangan pernah merangkai perintah shell dari input mentah (`exec`/`os.system`); gunakan `execFile`/`spawn` atau `subprocess.run([...])` dengan array argumen.
- Jangan minta password/token lewat argumen CLI (terlihat di `ps aux`); terima lewat environment variable, berkas, atau prompt tersembunyi.

## 4. Distribusi & Verifikasi
- Node.js: tambahkan shebang `#!/usr/bin/env node`, field `"bin"` di `package.json`, dan `chmod +x`.
- Uji skenario: `--help`, `--version`, input valid, input tidak valid, input via pipe (`echo ... | cli`), `NO_COLOR=1`, dan kode keluar (`echo $?`).
