---
name: rust-systems-cli
title: Pemrograman Rust (Systems, Async Tokio & CLI)
category: code
weight: 3
summary: Ownership/borrowing idiomatis, error handling thiserror/anyhow, serde, Tokio async, CLI clap, cargo test.
triggers: rust, rustlang, cargo, tokio, clap rust, serde, borrow checker, crate rust, rust cli, axum, actix
---
# Pemrograman Rust Aman, Cepat & Idiomatis

Tulis kode Rust yang memanfaatkan sistem tipe dan ownership untuk keamanan memori tanpa *runtime overhead*, bebas `unwrap()` sembarangan di kode produksi.

## 1. Ownership, Error Handling & Desain Tipe
- Gunakan `thiserror` untuk mendefinisikan enum error terstruktur di pustaka/domain, dan `anyhow` untuk aplikasi/CLI dengan `.context("...")`.
- **Hindari `.unwrap()` dan `.expect()` di jalur runtime** (kecuali di tes atau invarian statis yang terdokumentasi); gunakan operator `?`, `match`, `if let`, atau `.ok_or_else(...)`.
- Pilih borrowing (`&str`, `&[T]`) di parameter fungsi daripada memaksa kepemilikan (`String`, `Vec<T>`) bila tidak perlu memindah kepemilikan; gunakan `Cow<'_, str>` saat kloning hanya kadang diperlukan.
- Manfaatkan *newtype pattern* dan `enum` untuk membuat state tak valid mustahil direpresentasikan.

## 2. Ekosistem Produksi (CLI, Web & Async)
- **CLI**: `clap` (derive macro) + `serde`/`serde_json` + exit code bersih.
- **Async (Tokio / Axum)**: jangan pernah menjalankan I/O sinkron atau komputasi CPU lama langsung di task async—bungkus dalam `tokio::task::spawn_blocking`; hindari memegang `std::sync::Mutex` melewati titik `.await`.
- Verifikasi wajib: `cargo fmt --check`, `cargo clippy -- -D warnings`, dan `cargo test`.
