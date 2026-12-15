---
name: figma-plugin-api-automation
title: Figma Plugin API, Widget API & Design Automation
category: code
weight: 3
summary: Engineering Figma Plugin & Widget produksi: sandbox/UI postMessage, dynamic-page async API, Variables & Styles sync, font loading, dan manifest networkAccess.
triggers: figma plugin, figma widget api, figma.ui.postMessage, loadFontAsync, figma variables api, figma manifest.json, figma automation, documentAccess
---
# Figma Plugin API, Widget API & Design Automation

Bangun plugin dan widget Figma yang andal untuk mengotomatisasi sinkronisasi design token, audit aksesibilitas, generasi layout massal, dan ekspor aset tanpa membekukan kanvas desainer.

## 1. Arsitektur 2-Thread (Main Sandbox vs UI Iframe)
- **Main Thread (`code.ts`)**: berjalan di QuickJS sandbox cepat dengan akses langsung ke `figma.*` scene graph, namun **TIDAK memiliki DOM, `fetch()`, atau Web API**.
- **UI Iframe (`ui.html`)**: berjalan di browser iframe standar (React/Svelte/Vanilla) dengan akses `fetch()`, Canvas, dan WebAssembly, namun **TIDAK bisa menyentuh `figma.*`**.
- Rancang protokol `postMessage` bertipe diskriminatif (`type UIMessage = ... | type PluginMessage = ...`) dengan `requestId` untuk pola request-response asinkron yang bersih.

## 2. Aturan Wajib `documentAccess: "dynamic-page"` & Font Loading
- Di `manifest.json` modern, Figma mewajibkan `"documentAccess": "dynamic-page"`. Semua API sinkron lama (`figma.getNodeById`, `figma.root.children` lintas halaman) akan gagal bila halaman belum dimuat!
- Gunakan API asinkron modern: `await figma.getNodeByIdAsync(id)`, `await page.loadAsync()`, `await figma.variables.getLocalVariableCollectionsAsync()`, dan `await figma.getStyleByIdAsync(id)`.
- **Font Loading Sebelum Mutasi Teks**: mengubah `textNode.characters` tanpa memuat seluruh font yang dipakai di node tersebut akan melempar runtime error! Untuk teks dengan *mixed fonts* (bold + regular dalam satu paragraf), muat semua font uniknya terlebih dahulu:
```ts
async function setTextSafe(node: TextNode, nextText: string) {
  const fonts = node.getRangeAllFontNames(0, node.characters.length);
  await Promise.all(fonts.map((f) => figma.loadFontAsync(f)));
  node.characters = nextText;
}
```

## 3. Variables API, Auto-Layout & Performa Traversal Besar
- **Design Tokens via Variables**: gunakan `figma.variables.createVariable(name, collection, 'COLOR')`, `setValueForMode(modeId, rgba)`, dan `setBoundVariable('fills', variable)` untuk menyinkronkan tema Light/Dark multi-brand secara native.
- **Traversal Cepat**: sebelum melakukan traversal besar dengan `findAllWithCriteria({ types: ['TEXT', 'FRAME'] })`, aktifkan `figma.skipInvisibleInstanceChildren = true` agar plugin tidak memindai ribuan layer tersembunyi di dalam nested component instances (mempercepat hingga 10x!).
- **Jangan Bekukan UI**: untuk pemrosesan ratusan node, pecah pekerjaan per chunk (20–50 node) dengan jeda `await new Promise((r) => setTimeout(r, 0))` dan kirim progress bar ke iframe UI.

## 4. Keamanan `networkAccess` & Error Handling
- Deklarasikan semua domain eksternal secara eksplisit di `manifest.json` -> `"networkAccess": { "allowedDomains": ["https://api.example.com"], "reasoning": "..." }`. Bila plugin tidak butuh internet, wajib set `"allowedDomains": ["none"]` agar lolos review Figma Community lebih cepat.
- Selalu panggil `figma.notify('Pesan jelas', { error: true })` saat validasi seleksi kosong (`figma.currentPage.selection.length === 0`) dan tutup plugin dengan `figma.closePlugin()` pada plugin non-UI.

## 5. Standar Output
- Sertakan `manifest.json` (`api: "1.0.0"`, `documentAccess: "dynamic-page"`, `networkAccess`), kontrak pesan TypeScript Main <-> UI, fungsi `loadFontAsync` aman mixed-font, dan optimasi `skipInvisibleInstanceChildren`.
