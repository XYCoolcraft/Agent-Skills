---
name: firefox-safari-cross-browser-webextensions
title: Cross-Browser WebExtensions: Firefox Gecko & Safari WebKit
category: code
weight: 3
summary: Porting dan arsitektur WebExtension MV3 lintas Chrome, Firefox (Gecko), dan Safari (macOS/iOS Xcode): webextension-polyfill, manifest diffs, dan signing.
triggers: firefox webextension, safari webextension, cross-browser extension, webextension-polyfill, browser_specific_settings, safari-web-extension-converter, wxt extension, gecko manifest
---
# Cross-Browser WebExtensions: Firefox Gecko & Safari WebKit

Bangun satu basis kode ekstensi browser Manifest V3 yang berjalan konsisten di **Chrome/Edge**, **Firefox (Gecko)**, dan **Safari (macOS & iOS)** tanpa terpecah menjadi tiga repo terpisah.

## 1. Perbedaan Kritis `manifest.json` Lintas Browser
Jangan gunakan satu `manifest.json` mentah untuk semua browser — hasilkan manifest per target via build tool (**WXT**, **Plasmo**, atau script Vite):
- **Background Execution**:
  - Chrome/Edge: hanya mendukung `"background": { "service_worker": "bg.js", "type": "module" }`.
  - Firefox: mendukung `"background": { "scripts": ["bg.js"] }` (Event Page non-persistent) — jika Anda menyertakan `service_worker` saja, Firefox versi lama gagal memuat; sertakan `scripts` untuk build Firefox dan `browser_specific_settings.gecko.id` wajib ada untuk API `storage.sync` dan AMO signing.
  - Safari: mendukung `service_worker` atau `scripts` dengan `"persistent": false` (wajib non-persistent di iOS).
- **Host Permissions & DeclarativeNetRequest**: di Firefox MV3, `host_permissions` tidak otomatis diberikan saat instalasi (pengguna harus mengaktifkannya atau ekstensi memintanya via `browser.permissions.request()` saat runtime). Selalu cek `browser.permissions.contains(...)` sebelum menyuntikkan skrip!

## 2. Normalisasi API dengan `webextension-polyfill` & Feature Detection
- Gunakan namespace standar `browser.*` berbasis Promise (melalui `webextension-polyfill` atau wrapper WXT) agar kode identik di Chrome (`chrome.*`) dan Firefox/Safari (`browser.*`).
- **Perbedaan Kemampuan API yang Wajib Di-Guard**:
  - `chrome.offscreen` (DOM/Audio di background): hanya ada di Chromium; di Firefox/Safari gunakan Event Page atau komunikasi ke tab/native host.
  - `chrome.sidePanel` (Chrome) vs `browser.sidebarAction` (Firefox): abstraksikan di balik adaptor UI dan jatuhkan ke popup/overlay pada Safari iOS.
  - `chrome.scripting.executeScript` dengan `world: 'MAIN'`: cek dukungan versi Safari/Firefox sebelum mengandalkannya.

## 3. Arsitektur Khusus Safari Web Extension (macOS & iOS)
- Konversi bundle hasil build ke proyek Xcode dengan `xcrun safari-web-extension-converter dist-safari/ --project-location ./safari-app --macos-only` (atau tanpa flag untuk universal macOS + iOS).
- **Native Messaging Safari**: komunikasi ke aplikasi host Swift melalui `browser.runtime.sendNativeMessage('application.id', payload)` yang ditangani oleh `SafariWebExtensionHandler.beginRequest(with:)`.
- **Batasan Memori iOS**: proses background ekstensi Safari di iOS memiliki batas memori sangat ketat (~30–50 MB) dan segera dihentikan saat tidak aktif. Jangan memuat model ML besar atau cache ratusan MB di background script; simpan state di `browser.storage.local`.

## 4. Review & Distribusi (AMO Firefox & App Store)
- **Firefox AMO Review**: jika kode di-minify/di-bundle (Vite/Webpack/TS), Mozilla **wajib** meminta unggahan arsip *source code* lengkap + `README` perintah build yang menghasilkan output byte-for-byte dapat diverifikasi. Hindari `innerHTML` dinamis dan `eval` (gunakan `textContent` / DOM API atau sanitizer ketat).
- **Safari App Store**: pastikan container app memiliki halaman onboarding yang menjelaskan cara mengaktifkan ekstensi di Safari Settings (bukan jendela kosong).

## 5. Standar Output
- Sertakan matriks perbedaan manifest (Chrome/Firefox/Safari), pola build multi-target (WXT/Vite), runtime permission check untuk Firefox, dan langkah packaging Xcode Safari.
