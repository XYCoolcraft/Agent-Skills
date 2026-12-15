---
name: indexeddb-local-first-crdt-yjs
title: IndexedDB, Local-First Sync & CRDT dengan Yjs
category: code
weight: 3
summary: Arsitektur aplikasi local-first kolaboratif: IndexedDB/Dexie schema migration, Yjs CRDT shared types, y-indexeddb persistence, dan sync delta offline-online.
triggers: local-first, yjs crdt, y-indexeddb, indexeddb dexie, crdt sync, y-websocket, offline sync crdt, Y.Doc
---
# IndexedDB, Local-First Sync & CRDT dengan Yjs

Bangun aplikasi kolaboratif instan (editor dokumen, papan kanban, catatan offline-first) yang tetap 100% fungsional tanpa internet, lalu menyatukan suntingan paralel dari banyak perangkat secara deterministik tanpa konflik manual.

## 1. Fondasi IndexedDB Produksi (Schema, Versioning & Quota)
- Hindari menulis callback `IDBRequest` mentah tanpa wrapper promise (`idb` atau `Dexie.js`). Setiap perubahan indeks/store wajib menaikkan `version` secara monotonik dan mendefinisikan migrasi non-destruktif di `onupgradeneeded`.
- **Aturan Transaksi IndexedDB**: transaksi IDB otomatis *auto-commit* segera setelah event loop kosong dari operasi IDB. JANGAN pernah melakukan `await fetch(...)` atau `setTimeout` di tengah transaksi IndexedDB — hasilnya akan melempar `TransactionInactiveError`.
- **Storage Persistence & Eviction**: minta persistensi lewat `await navigator.storage.persist()` dan pantau sisa kuota dengan `navigator.storage.estimate()` agar browser tidak menghapus data lokal diam-diam saat disk penuh.

## 2. Pemodelan Data CRDT dengan Yjs (`Y.Doc`)
- Pilih tipe bersama Yjs sesuai struktur data agar resolusi konflik semantik terjaga:
  - `Y.Text` / `Y.XmlFragment`: teks kolaboratif dan rich text (ProseMirror/TipTap/CodeMirror).
  - `Y.Map`: objek key-value (properti node kanvas, metadata tugas) dengan resolusi Last-Write-Wins per key.
  - `Y.Array`: daftar terurut (gunakan `Y.Map` di dalam `Y.Array` atau fractional indexing untuk drag-reorder agar tidak terduplikasi saat dua user memindahkan item sama bersamaan).
```ts
import * as Y from 'yjs';
import { IndexeddbPersistence } from 'y-indexeddb';
import { WebsocketProvider } from 'y-websocket';

const doc = new Y.Doc();
const idbProvider = new IndexeddbPersistence('workspace-doc-42', doc);
await idbProvider.whenSynced;

const wsProvider = new WebsocketProvider('wss://sync.example.com', 'workspace-doc-42', doc, {
  connect: navigator.onLine,
});
```

## 3. Sync Protocol, Awareness & Compaction
- **State Vector Delta Sync**: saat perangkat kembali online, klien dan server hanya bertukar `Y.encodeStateVector(doc)` dan `Y.encodeStateAsUpdate(doc, remoteStateVector)` — bukan seluruh dokumen — sehingga bandwidth minimal dan penggabungan bersifat *commutative, associative, dan idempotent*.
- **Awareness Ephemeral**: simpan kursor user, nama, seleksi teks, dan status online di `wsProvider.awareness` (tidak dipersistensikan ke `Y.Doc` agar tidak membengkakkan riwayat CRDT).
- **Garbage Collection & Snapshot**: aktifkan `gc: true` (default) kecuali Anda butuh fitur *time-travel history* penuh, dan lakukan pemadatan berkala di server (`Y.mergeUpdates`) agar daftar update biner tidak membengkak ribuan baris.

## 4. Edge Cases & Failure Modes
- **Multi-Tab Locking**: jika pengguna membuka 2 tab aplikasi yang sama, `y-indexeddb` otomatis menyinkronkan perubahan antar tab via `BroadcastChannel` / IDB; pastikan tidak ada dua `IndexeddbPersistence` untuk nama DB sama dalam satu tab.
- **Migrasi Skema CRDT**: jangan pernah mengubah tipe nilai untuk key `Y.Map` yang sudah ada di klien versi lama (mis. string -> array) secara in-place; buat key baru (`v2_tags`) dengan pembacaan backward-compatible.

## 5. Standar Output
- Sajikan arsitektur layer lokal (IDB + Y.Doc), pola provider offline/online, strategi pemadatan update di backend, dan penanganan migrasi skema aman.
