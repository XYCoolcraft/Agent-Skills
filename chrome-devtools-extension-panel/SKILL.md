---
name: chrome-devtools-extension-panel
title: Chrome DevTools Extension, Custom Panels & CDP
category: code
weight: 3
summary: Membangun ekstensi Chrome DevTools MV3: devtools_page, panels.create, inspectedWindow.eval, chrome.debugger (CDP), dan message routing aman.
triggers: devtools extension, chrome.devtools, devtools_page, inspectedWindow, chrome.debugger, devtools panel, cdp extension, sidebarPane
---
# Chrome DevTools Extension, Custom Panels & CDP

Bangun ekstensi inspeksi dan debugging profesional (seperti React/Vue/Redux DevTools atau network/state inspector kustom) yang berjalan di dalam Chrome DevTools dengan Manifest V3 dan arsitektur pesan yang bersih.

## 1. Topologi 4-Konteks & Routing Pesan MV3
Ekstensi DevTools memiliki **4 konteks terisolasi** yang tidak saling berbagi memori JS:
1. **Inspected Page (Main World)**: aplikasi web yang sedang diinspeksi.
2. **Content Script (Isolated World)**: jembatan DOM yang meneruskan pesan `window.postMessage` ke background.
3. **Background Service Worker**: router pesan berbasis `tabId` (karena DevTools dan Content Script tidak bisa terhubung langsung tanpa port di background!).
4. **DevTools Page & Custom Panel**: UI inspektor Anda yang dibuat lewat `chrome.devtools.panels.create(...)`.

- **Wajib Pemetaan `tabId` di Background**: saat panel dibuka, buat koneksi long-lived `const port = chrome.runtime.connect({ name: 'devtools-panel' })` lalu segera kirim `{ type: 'INIT', tabId: chrome.devtools.inspectedWindow.tabId }`. Di Service Worker, simpan map `tabId -> port` dan bersihkan di `port.onDisconnect`!

## 2. Inspeksi Halaman: `inspectedWindow.eval`, Network & CDP
- **Eksekusi Terkontrol (`chrome.devtools.inspectedWindow.eval`)**: evaluasi ekspresi ringan di konteks halaman yang sedang diinspeksi. Selalu periksa argumen kedua `exceptionInfo` (`isException`, `isError`, `value`) dan hindari mengembalikan objek sirkular (hanya data JSON-serializable).
- **Network Listener (`chrome.devtools.network.onRequestFinished`)**: tangkap HAR entry dan panggil `request.getContent((body, encoding) => ...)` untuk menganalisis payload GraphQL/gRPC/REST secara real-time tanpa perlu izin `webRequest`.
- **Chrome DevTools Protocol (`chrome.debugger`)**: gunakan hanya jika API `chrome.devtools.*` tidak mencukupi (mis. memicu heap snapshot, menangkap console trace mendalam, atau emulasi CPU/network). Ingat: `chrome.debugger.attach` menampilkan banner kuning *"started debugging this browser"* di atas tab, dan wajib `detach` saat panel ditutup.

## 3. UI Panel, Tema DevTools & Performa
- **Sinkronisasi Tema Dark/Light**: baca `chrome.devtools.panels.themeName` (`'default'` vs `'dark'`) agar panel Anda menyatu secara visual dengan DevTools bawaan Chrome.
- **Sidebar Pane di Elements Panel**: gunakan `chrome.devtools.panels.elements.createSidebarPane(...)` + `onSelectionChanged` untuk menampilkan properti komponen kustom dari elemen `$0` yang sedang dipilih di tab Elements.
- **Anti-Freeze Saat Traffic Tinggi**: bila halaman yang diinspeksi mengirim 500 event/detik (mis. state mutations), lakukan batching di Content Script (flush tiap 50–100ms) dan gunakan virtualized list di UI panel.

## 4. Edge Cases & Keamanan MV3
- **Service Worker Tidur**: MV3 Service Worker dapat berhenti setelah 30 detik idle meskipun DevTools terbuka; tangani `port.onDisconnect` di panel dengan auto-reconnect ringan.
- **Validasi Origin & Source**: di Content Script yang mendengarkan `window.addEventListener('message', ...)`, selalu cek `event.source === window` dan signature `source: 'my-devtools-hook'` agar iframe pihak ketiga tidak bisa memalsukan pesan ke panel.

## 5. Standar Output
- Sertakan `manifest.json` MV3 dengan `devtools_page`, diagram/kode routing 4-konteks berbasis `tabId`, pembuatan panel + sinkronisasi tema, dan cleanup port/debugger.
