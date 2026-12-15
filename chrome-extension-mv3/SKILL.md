---
name: chrome-extension-mv3
title: Ekstensi Browser Chrome/Edge (Manifest V3)
category: code
weight: 3
summary: Manifest V3, service worker, content scripts, message passing, chrome.storage, izin minimal.
triggers: chrome extension, ekstensi chrome, browser extension, manifest v3, manifest.json extension, content script, popup extension, edge extension, firefox addon
---
# Pengembangan Ekstensi Browser Modern (Manifest V3)

Bangun ekstensi Chrome/Edge/Brave (dan kompatibel Firefox WebExtensions) yang patuh kebijakan Manifest V3, hemat memori, dan aman dari celah lintas-konteks.

## 1. Arsitektur Manifest V3
- **Background Service Worker** (`background.service_worker`): bersifat *ephemeral* (bisa tidur kapan saja!). **JANGAN simpan state penting di variabel global memori**—persistenkan ke `chrome.storage.local` / `chrome.storage.session` dan gunakan `chrome.alarms` pengganti `setInterval`.
- **Izin Prinsip Minimal (*Least Privilege*)**: minta hanya permission yang benar-benar dipakai; gunakan `activeTab` + `scripting` alih-alih `<all_urls>` bila aksi hanya berjalan saat pengguna mengeklik ikon ekstensi.
- **CSP Ketat MV3**: nol inline `<script>` di `popup.html`/`options.html`, nol `eval()`, semua skrip harus lokal di dalam paket ekstensi.

## 2. Content Script, Isolasi UI & Message Passing
- Suntikkan UI overlay di dalam **Shadow DOM** agar CSS situs host tidak merusak tampilan ekstensi (dan sebaliknya).
- Komunikasi antar-konteks (`popup ↔ service worker ↔ content script`): selalu validasi bentuk pesan, kembalikan `true` pada `chrome.runtime.onMessage` bila merespons secara `async`, dan cek `chrome.runtime.lastError`.
- Sediakan struktur lengkap siap muat di `chrome://extensions` (Load Unpacked) termasuk ikon 16/48/128px, popup, options, dan instruksi pengujian.
