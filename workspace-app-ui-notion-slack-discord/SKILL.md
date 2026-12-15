---
name: workspace-app-ui-notion-slack-discord
title: Workspace App UI Architecture: Notion, Slack & Discord Patterns
category: code
weight: 3
summary: Arsitektur antarmuka produktivitas kompleks: command palette Cmd+K, resizable multi-pane, keyboard shortcut registry, optimistic channel switching, dan presence.
triggers: command palette, cmdk, resizable pane, notion ui, slack ui, discord ui, keyboard shortcuts app, multi-pane layout
---
# Workspace App UI Architecture: Notion, Slack & Discord Patterns

Rancang antarmuka aplikasi produktivitas padat-informasi (*power-user SaaS*) seperti Notion, Linear, Slack, dan Discord yang terasa instan (< 50ms respons interaksi), keyboard-first, dan tetap rapi di ribuan item.

## 1. Multi-Pane Resizable Shell & Persistent Layout State
- Pisahkan shell aplikasi menjadi zona deterministik: **Rail/Org Switcher** (fixed 56–68px), **Sidebar Navigasi** (resizable 220–360px, collapsible via `Cmd/Ctrl+\`), **Main Canvas** (`min-width: 0; flex: 1`), dan **Inspector/Thread Drawer** opsional (overlay di < 1024px, split-pane di desktop lebar).
- Simpan lebar panel dan status collapse ke `localStorage` + cookie (untuk SSR tanpa layout jump) dan pastikan handler resize memakai `Pointer Events` (`setPointerCapture`) + CSS custom property (`--sidebar-w`) agar 60 FPS tanpa re-render React per piksel.

## 2. Command Palette (`Cmd+K`) & Scoped Keyboard Shortcut Engine
- Bangun **Command Registry Terpusat** (bukan `window.addEventListener('keydown')` tersebar di 40 komponen yang saling bertabrakan):
  - Setiap aksi punya `id`, `label`, `keywords`, `shortcut` (otomatis format `⌘` di macOS vs `Ctrl` di Windows/Linux), `scope` (`global`, `editor`, `modal`, `table`), dan `when()` guard.
  - **Proteksi Input Aktif**: shortcut huruf tunggal (seperti `c` untuk buat issue, `j`/`k` untuk navigasi daftar) **wajib diabaikan** ketika `document.activeElement` berada di dalam `<input>`, `<textarea>`, `<select>`, atau `[contenteditable="true"]`!
  - Dukung *fuzzy matching* + *frecency ranking* (kombinasi frekuensi dan recency penggunaan) pada Command Palette (`cmdk` atau custom Combobox ARIA).

## 3. Instant Perceived Performance (Zero-Spinner Switching)
- **Stale-While-Revalidate + Prefetch on Hover/Focus**: saat pengguna berpindah channel/dokumen, tampilkan cache lokal secara sinkron (0ms) lalu sinkronkan delta terbaru di latar belakang.
- **Optimistic Mutations dengan Temp ID**: saat mengirim pesan chat atau membuat blok Notion baru, segera masukkan item dengan `clientTempId` (tampilan opacity 0.7 atau indikator jam kecil), lalu rekonsiliasi dengan ID server saat ACK tiba — lengkap dengan tombol *"Coba lagi"* jika gagal.
- **Scroll Anchoring untuk Chat/Feed**: pertahankan posisi baca pengguna saat pesan baru masuk (auto-scroll ke bawah **hanya** jika pengguna berada dalam jarak < 80px dari dasar; selain itu tampilkan pill *"3 pesan baru ↓"*), dan pertahankan offset scroll saat memuat riwayat lama ke atas (`overflow-anchor` / kompensasi `scrollHeight`).

## 4. Presence, Unread State & Edge Cases
- Pisahkan state **Presence** (online/idle/typing) ke store terisolasi agar update *typing indicator* setiap 500ms tidak memicu re-render daftar pesan.
- Terapkan **Roving Tabindex** pada sidebar tree dan daftar channel agar pengguna bisa berpindah dengan tombol Panah Atas/Bawah tanpa menekan Tab 100 kali.

## 5. Standar Output
- Sertakan arsitektur shell layout + CSS custom properties, skema Command & Shortcut Registry dengan proteksi input aktif, dan strategi scroll anchoring + optimistic reconciliation.
