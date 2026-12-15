---
name: electron-desktop-app
title: Aplikasi Desktop Electron & Tauri
category: code
weight: 3
summary: Isolasi proses Main/Renderer, preload contextBridge, IPC aman, native dialog/tray, packaging & auto-update.
triggers: electron, electronjs, tauri, aplikasi desktop, desktop app, exe app, contextbridge, ipcmain, preload electron, electron-builder
---
# Pengembangan Aplikasi Desktop Aman (Electron / Tauri)

Bangun aplikasi desktop lintas-platform (Windows, macOS, Linux) yang ringan, responsif, terasa native, dan mematuhi standar keamanan isolasi proses.

## 1. Keamanan Proses (Wajib di Electron)
- Selalu aktifkan pada setiap `BrowserWindow`:
  ```js
  webPreferences: {
    contextIsolation: true,
    nodeIntegration: false,
    sandbox: true,
    preload: path.join(__dirname, 'preload.js'),
  }
  ```
- **Ekspos API sempit lewat `contextBridge.exposeInMainWorld`**: jangan pernah mengekspos `ipcRenderer` mentah secara langsung; bungkus per aksi spesifik (`openFile: () => ipcRenderer.invoke('dialog:open')`).
- Validasi pengirim & argumen di setiap `ipcMain.handle`, blokir navigasi eksternal tak terduga (`will-navigate`, `setWindowOpenHandler`), dan pasang CSP ketat.

## 2. Integrasi Native & Performa
- Gunakan `app.getPath('userData')` untuk menyimpan konfigurasi/database SQLite pengguna (jangan menulis ke folder instalasi aplikasi).
- Manfaatkan fitur native: menu aplikasi, system tray, shortcut global seperlunya, dialog berkas OS, dan *single-instance lock* (`app.requestSingleInstanceLock()`).
- Untuk aplikasi ultra-ringan berbasis Rust + WebView, terapkan arsitektur serupa di **Tauri** (command `#[tauri::command]` + capability permissions ketat).
