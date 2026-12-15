---
name: webassembly-rust-wasm
title: WebAssembly (Rust/WASM) High-Performance Web
category: code
weight: 3
summary: Kompilasi dan integrasi Rust ke WebAssembly: wasm-bindgen, minimasi overhead boundary JS-WASM, ukuran bundle kecil, dan eksekusi di Web Worker.
triggers: webassembly, wasm, wasm-pack, wasm-bindgen, rust wasm
---

# WebAssembly (Rust/WASM) High-Performance Web

WebAssembly hanya mempercepat aplikasi web jika biaya penyalinan data melewati batas JS ↔ WASM jauh lebih kecil daripada komputasi di dalamnya.

## 1. Kapan WASM Layak Dipakai
- **Cocok**: Codec audio/video/gambar, simulasi fisika/CAD, parser format biner/SQL/PDF, kompresi, kriptografi massal, engine game/layout.
- **Tidak Cocok**: Manipulasi DOM langsung, ribuan panggilan fungsi mikro per frame dengan string kecil (overhead marshalling JS ↔ WASM justru lebih lambat dari V8 JIT).

## 2. Optimasi Boundary & Memori
- **Batching di Boundary**: Kirim satu buffer besar (`Uint8Array` / `Float32Array`) sekali jalan ketimbang memanggil fungsi WASM di dalam loop JS.
- **Zero-Copy View**: Jika data besar diproses berulang, alokasikan buffer di linear memory WASM dan baca langsung lewat `new Uint8Array(wasm.memory.buffer, ptr, len)` (hati-hati: view menjadi invalid jika linear memory melakukan `grow()`!).
- **Jalankan di Web Worker**: Komputasi WASM berat tetap memblokir UI jika dijalankan di main thread; taruh di Worker dan komunikasikan via `Transferable` (`ArrayBuffer`) atau `SharedArrayBuffer` (dengan COOP/COEP headers untuk multithreading Rayon).

## 3. Minimasi Ukuran Bundle `.wasm`
- Di `Cargo.toml` (`[profile.release]`): set `opt-level = "z"` (atau `"s"`), `lto = true`, `codegen-units = 1`, `panic = "abort"`, `strip = true`.
- Jalankan `wasm-opt -Oz` (Binaryen) pasca-build dan pastikan server menyajikan `.wasm` dengan `Content-Type: application/wasm` + kompresi Brotli/Gzip serta `WebAssembly.instantiateStreaming`.

## 4. Standar Output
- Sertakan `Cargo.toml`, kode Rust `#[wasm_bindgen]` yang minim alokasi lintas boundary, wrapper JS/Worker pemanggilnya, dan perintah build `wasm-pack` + `wasm-opt`.
