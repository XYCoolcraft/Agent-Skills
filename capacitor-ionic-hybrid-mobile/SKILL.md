---
name: capacitor-ionic-hybrid-mobile
title: Capacitor & Ionic Hybrid Mobile Native Bridge
category: code
weight: 3
summary: Engineering aplikasi mobile hybrid Capacitor 6+ & Ionic: native bridge plugins, safe-area insets, deep links, status bar/keyboard UX, dan build iOS/Android.
triggers: capacitorjs, ionic capacitor, capacitor config, capacitor plugin, hybrid mobile webview, safe-area-inset, cap sync, deep link capacitor
---
# Capacitor & Ionic Hybrid Mobile Native Bridge

Ubah aplikasi web modern (React/Vue/Angular/Svelte) menjadi aplikasi iOS & Android berkualitas produksi dengan **Capacitor 6+**, akses penuh ke API native, performa WebView mulus, dan kepatuhan standar App Store / Play Store.

## 1. Arsitektur Project, `capacitor.config.ts` & Native Sync
- Jangan pernah mengedit file web di dalam folder `android/` atau `ios/` — sumber kebenaran web berada di `dist/` dan disalin lewat `npx cap sync`.
- Simpan folder `android/` dan `ios/` di dalam Git (bukan `.gitignore`) karena konfigurasi native (`Info.plist`, `AndroidManifest.xml`, entitlement, signing, icon) adalah aset sumber produksi.
- Gunakan `CapacitorHttp` (atau plugin native HTTP) hanya bila perlu melewati batasan CORS/cookie pihak ketiga; untuk API milik sendiri, konfigurasikan CORS eksplisit untuk origin `capacitor://localhost` (iOS) dan `https://localhost` (Android dengan `androidScheme: 'https'`).

## 2. Native UX Polish (Anti "Webview Murahan")
- **Safe Area & Edge-to-Edge**: wajib tambahkan `viewport-fit=cover` di `<meta name="viewport">`, lalu terapkan `padding-top: env(safe-area-inset-top)` dan `padding-bottom: env(safe-area-inset-bottom)` pada header/tab-bar agar tidak tertabrak Dynamic Island, notch, atau gesture bar Android 15 edge-to-edge.
- **Keyboard & Status Bar**: konfigurasikan `@capacitor/keyboard` (`resize: KeyboardResize.Body` atau `Native`) dan `@capacitor/status-bar` agar input form tidak tertutup keyboard virtual dan warna ikon status bar mengikuti tema Light/Dark.
- **Hardware Back Button Android**: dengarkan `App.addListener('backButton', ({ canGoBack }) => ...)` untuk menutup modal/drawer terlebih dahulu sebelum memanggil `history.back()` atau konfirmasi keluar aplikasi.
- **Touch Ergonomics**: tambahkan `user-select: none` pada kontrol UI (bukan konten artikel), `-webkit-tap-highlight-color: transparent`, dan `overscroll-behavior-y: none` pada shell utama agar tidak muncul rubber-band scroll yang aneh.

## 3. Native Plugins, Secure Storage & Deep Linking
- **JANGAN Simpan Token Auth di `localStorage`**: iOS/Android dapat membersihkan penyimpanan WebView saat memori rendah. Simpan refresh token di Keychain (iOS) / Keystore (Android) melalui plugin secure storage terenkripsi (mis. `capacitor-secure-storage-plugin` atau `@capacitor/preferences` hanya untuk setting non-sensitif).
- **Universal Links (iOS) & App Links (Android)**: host file `/.well-known/apple-app-site-association` dan `/.well-known/assetlinks.json` di domain HTTPS, lalu tangani event `App.addListener('appUrlOpen', ({ url }) => router.push(...))` untuk navigasi langsung ke rute dalam aplikasi.
- **Custom Native Plugin**: bila fitur native belum tersedia, buat Capacitor Plugin lokal (Swift untuk iOS, Kotlin untuk Android) dengan kontrak TypeScript `registerPlugin<MyPlugin>('MyPlugin')` dan implementasi web fallback.

## 4. Edge Cases & App Store Review Compliance
- **Guideline 4.2 (Minimum Functionality)**: App Store menolak aplikasi yang hanya membungkus website statis. Pastikan ada navigasi native-feel, dukungan offline/skeleton yang baik, haptics (`@capacitor/haptics`), push notifications, atau fitur kamera/biometrik yang relevan.
- **Live Update (OTA)**: jika memakai OTA web bundle update, dilarang mengubah fungsi inti atau menambahkan kode native; hanya untuk patch UI/JS.

## 5. Standar Output
- Sertakan `capacitor.config.ts`, CSS safe-area & touch polish, handler Android back button + `appUrlOpen`, dan checklist perizinan `Info.plist` / `AndroidManifest.xml`.
