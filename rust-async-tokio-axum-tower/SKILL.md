---
name: rust-async-tokio-axum-tower
title: Rust Async Production Backends (Tokio, Axum & Tower)
category: code
weight: 3
summary: Membangun backend Rust berkinerja ekstrem dengan Tokio, Axum, dan Tower: menghindari blocking executor, middleware layer, SQLx pooling, graceful shutdown, dan error handling.
triggers: tokio, axum, tower middleware, rust async, spawn_blocking, sqlx rust, rust backend, axum router
---

# Rust Async Production Backends (Tokio, Axum & Tower)

Kombinasi **Tokio** (work-stealing async runtime), **Axum** (web framework ergonomis berbasis Hyper), dan **Tower** (komposisi middleware composable) menghasilkan layanan backend dengan penggunaan RAM puluhan MB, latensi p99 sub-milidetik tanpa GC pause, dan keamanan memori pada compile-time.

## 1. Aturan Emas Tokio Executor (Jangan Blokir Worker Thread!)
Tokio menjalankan ribuan task pada sedikit worker thread (default = jumlah CPU core). Satu panggilan blocking (kompresi, `argon2` password hashing, SQLite sync, atau `std::thread::sleep`) yang berjalan > 10–100µs akan melumpuhkan seluruh task lain di thread tersebut!
- **Offload CPU/Sync Work**: Wajib bungkus tugas CPU-heavy atau blocking I/O dengan **`tokio::task::spawn_blocking(move || ...)`** (atau gunakan thread pool `rayon` terpisah untuk komputasi berat agar tidak memenuhi blocking pool Tokio).
- **Jangan Tahan `std::sync::MutexGuard` Melewati `.await`**: Kompiler akan menolak karena `!Send`; bahkan jika memakai `tokio::sync::Mutex`, hindari menahannya melewati operasi jaringan/DB agar tidak menciptakan bottleneck global — ekstrak data cepat di dalam scope `{ let guard = state.lock(); ... }` lalu `.await` di luar lock.

## 2. Arsitektur Axum + Tower Middleware Produksi
Susun `Router` dengan `Arc<AppState>` ringan (berisi `PgPool` SQLx, `reqwest::Client`, config), dan gunakan `tower::ServiceBuilder` untuk urutan middleware yang bersih:
```rust
use axum::{routing::get, Router};
use std::time::Duration;
use tower::ServiceBuilder;
use tower_http::{
    compression::CompressionLayer,
    limit::RequestBodyLimitLayer,
    timeout::TimeoutLayer,
    trace::TraceLayer,
};

pub fn build_app(state: AppState) -> Router {
    Router::new()
        .route("/healthz", get(|| async { "ok" }))
        .nest("/api/v1", api_routes())
        .with_state(state)
        .layer(
            ServiceBuilder::new()
                .layer(TraceLayer::new_for_http())
                .layer(TimeoutLayer::new(Duration::from_secs(15)))
                .layer(RequestBodyLimitLayer::new(2 * 1024 * 1024)) // 2MB
                .layer(CompressionLayer::new()),
        )
}
```
- **Error Handling Bersih (`IntoResponse`)**: Definisikan enum `AppError` memakai `thiserror` yang mengimplementasikan `IntoResponse`, mencatat detail internal lewat `tracing::error!`, dan mengembalikan RFC 9457 JSON bersih tanpa membocorkan stack trace/SQL ke klien!
- **Graceful Shutdown**: Hubungkan `axum::serve(listener, app).with_graceful_shutdown(shutdown_signal())` yang mendengarkan `SIGINT` dan `SIGTERM` agar koneksi in-flight selesai tuntas sebelum container mati.

## 3. Observabilitas, SQLx & Build Produksi
- **Tracing**: Gunakan crate `tracing` + `tracing-subscriber` (JSON formatter di prod) + `tracing-opentelemetry`, dan pasang `#[tracing::instrument(skip(pool, secret))]` untuk propagasi span otomatis.
- **SQLx Compile-Time Checked Queries**: Gunakan `sqlx::query_as!` dengan `cargo sqlx prepare` (`SQLX_OFFLINE=true`) agar Docker build tetap memverifikasi seluruh SQL terhadap skema tanpa membutuhkan DB live saat build!
- **Release Profile**: Di `Cargo.toml`, set `lto = "thin"`, `codegen-units = 1`, `strip = true`, dan pertimbangkan `jemalloc` (`tikv-jemallocator`) pada Linux musl/glibc untuk mengurangi fragmentasi memori jangka panjang.

## 4. Failure Modes & Mitigasi
- **Cancel Safety di `tokio::select!`**: Jika branch kalah dibatalkan di tengah jalan, future non-cancel-safe (seperti `AsyncWriteExt::write_all` sebagian) bisa meninggalkan state parsial. Gunakan operasi cancel-safe atau pin future di luar loop.
- **Unbounded Channels (`mpsc::unbounded_channel`)**: Memungkinkan producer cepat menghabiskan RAM hingga OOM -> wajib gunakan **`mpsc::channel(capacity)`** untuk backpressure alami.

## 5. Standar Output
- Sajikan struktur modular Axum + `AppState` + `AppError` (`IntoResponse`), stack `ServiceBuilder` Tower, kode graceful shutdown `SIGTERM`, dan konfigurasi `Cargo.toml` release + Dockerfile Distroless.
