---
name: tauri-v2-rust-desktop-mobile
title: Tauri v2 Rust Desktop & Mobile App Engineering
category: code
weight: 3
summary: Arsitektur aplikasi desktop/mobile super ringan dengan Tauri v2: Rust IPC commands, Channels streaming, Capabilities/ACL security, sidecars, dan auto-updater.
triggers: tauri v2, tauri rust, tauri invoke, tauri capabilities, tauri command, tauri sidecar, tauri updater, src-tauri
---
# Tauri v2 Rust Desktop & Mobile App Engineering

Bangun aplikasi desktop (Windows, macOS, Linux) dan mobile (iOS, Android) berukuran biner < 10 MB dan konsumsi RAM rendah dengan memadukan frontend web modern dan backend Rust yang aman di **Tauri v2**.

## 1. Rust IPC Commands, State & Streaming via `Channel`
- Ekspos operasi sistem (filesystem, SQLite, kripto, OS native) melalui `#[tauri::command]` dengan tipe error serializable (jangan return `anyhow::Error` mentah; buat enum error dengan `thiserror` + `Serialize`):
```rust
#[derive(Debug, thiserror::Error, serde::Serialize)]
#[serde(tag = "kind", content = "message")]
pub enum AppError {
    #[error("IO error: {0}")]
    Io(String),
    #[error("Unauthorized path")]
    Forbidden,
}

#[tauri::command]
async fn process_batch(
    files: Vec<String>,
    on_progress: tauri::ipc::Channel<u32>,
    state: tauri::State<'_, AppState>,
) -> Result<usize, AppError> {
    for (idx, path) in files.iter().enumerate() {
        state.worker.run(path).await.map_err(|e| AppError::Io(e.to_string()))?;
        let _ = on_progress.send(((idx + 1) * 100 / files.len()) as u32);
    }
    Ok(files.len())
}
```
- **Wajib `async` untuk Operasi Berat**: command non-async di Tauri berjalan di **main UI thread** dan akan membekukan jendela! Selalu gunakan `async fn` (atau `tauri::async_runtime::spawn_blocking` untuk CPU-bound) dan gunakan **`tauri::ipc::Channel`** untuk streaming progress/log berkecepatan tinggi alih-alih event global `emit`.

## 2. Model Keamanan Capabilities & ACL (Tauri v2)
- Di Tauri v2, `allowlist` v1 sudah diganti oleh sistem **Capabilities** di `src-tauri/capabilities/*.json`.
- Terapkan **Principle of Least Privilege**: batasi permission per jendela (`"windows": ["main"]`) dan scope path eksplisit (mis. hanya `$APPDATA/**`, BUKAN `**` seluruh hard disk!):
```json
{
  "identifier": "main-capability",
  "windows": ["main"],
  "permissions": [
    "core:default",
    "fs:allow-read-text-file",
    { "identifier": "fs:scope", "allow": [{ "path": "$APPDATA/projects/*" }] }
  ]
}
```
- **CSP Ketat di `tauri.conf.json`**: jangan set `"csp": null` di produksi; kunci `default-src 'self'` dan daftar domain API secara eksplisit agar XSS di WebView tidak bisa mengakses command Rust.

## 3. Sidecars, Local DB, Updater & Code Signing
- **Sidecar Binaries**: bila perlu menjalankan biner eksternal (FFmpeg, Python CLI, Ollama), daftarkan di `bundle.externalBin` dengan target triple (`bin/ffmpeg-x86_64-pc-windows-msvc.exe`) dan panggil lewat `tauri-plugin-shell` dengan validasi argumen ketat (hindari shell injection).
- **Auto-Updater (`tauri-plugin-updater`)**: tandatangani seluruh artefak rilis dengan **minisign keypair** (public key di `tauri.conf.json`, private key + password hanya di GitHub Secrets CI) agar update OTA terverifikasi kriptografis.
- **Desktop Code Signing**: rencanakan sejak awal Apple Developer ID + Notarization (macOS) dan EV/OV Code Signing Certificate (Windows) agar tidak diblokir Gatekeeper/SmartScreen.

## 4. Edge Cases & Perbedaan WebView Lintas OS
- Windows memakai WebView2 (Chromium), macOS/iOS memakai WKWebView (WebKit), Linux memakai WebKitGTK. Uji fitur CSS/JS baru (mis. WebGPU, `showSaveFilePicker`) di ketiga engine dan gunakan `@tauri-apps/plugin-dialog` alih-alih dialog file browser yang tidak konsisten.

## 5. Standar Output
- Sertakan kode Rust command (`async` + `Channel` + `thiserror` error enum), pemanggilan TypeScript `invoke`, file JSON `capabilities` minimal-privilege, dan konfigurasi `tauri.conf.json`.
