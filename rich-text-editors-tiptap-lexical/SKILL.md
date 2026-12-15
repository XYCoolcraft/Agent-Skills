---
name: rich-text-editors-tiptap-lexical
title: Rich Text Editors: TipTap, ProseMirror & Lexical
category: code
weight: 3
summary: Engineering editor rich-text produksi dengan TipTap/ProseMirror dan Meta Lexical: custom schema/nodes, slash commands, mentions, kolaborasi Yjs, dan sanitasi.
triggers: tiptap editor, prosemirror, lexical editor, rich text editor, slash command editor, custom node tiptap, contenteditable editor, yjs tiptap
---
# Rich Text Editors: TipTap, ProseMirror & Lexical

Bangun editor dokumen/komentar yang stabil di seluruh browser (termasuk IME bahasa Asia, paste dari Word/Google Docs, dan kolaborasi real-time) tanpa terjebak bug klasik `contenteditable` mentah.

## 1. Memilih Engine: TipTap (ProseMirror) vs Lexical
- **TipTap v2/v3 (berbasis ProseMirror)**: ekosistem ekstensi paling matang, skema dokumen deklaratif yang ketat, integrasi **Yjs** (`@tiptap/extension-collaboration`) kelas produksi, cocok untuk editor gaya Notion, CMS, dan dokumen kolaboratif.
- **Lexical (Meta)**: sangat ringan, model state berbasis *EditorState immutable* + *node reconciliation* yang cepat, terintegrasi erat dengan React, unggul untuk input chat/komentar kaya fitur, feed sosial, dan skenario banyak instance editor di satu halaman.

## 2. Schema Design, Custom Nodes & NodeViews
- **Simpan JSON Terstruktur, Bukan Hanya HTML**: jadikan ProseMirror/Lexical JSON sebagai format penyimpanan kanonis (mudah divalidasi, dimigrasi, dan dirender ulang ke Web/Mobile/PDF), dan hasilkan HTML hanya untuk preview/email/SEO.
- **Custom Node dengan React NodeView (TipTap)**: untuk blok interaktif (callout, embed video, kartu tugas, tabel harga), definisikan `Node.create({ name, group: 'block', atom: true, addAttributes, parseHTML, renderHTML, addNodeView })`.
- **Slash Commands & `@mentions`**: gunakan plugin `@tiptap/suggestion` + Floating UI untuk positioning popover akurat terhadap koordinat kursor (`clientRect`), lengkap dengan keyboard nav (`ArrowUp`/`ArrowDown`/`Enter`/`Escape`).

## 3. Paste Sanitization, Upload Gambar & Performa
- **Paste dari Word/Google Docs**: bersihkan style inline sampah (`mso-*`, `font-family` liar, `<span>` bersarang) melalui `transformPastedHTML` di ProseMirror atau `DOMConversionMap` di Lexical agar hanya node yang diizinkan skema yang masuk.
- **Image Paste/Drop Pipeline**: JANGAN biarkan gambar di-paste sebagai base64 data URI raksasa ke dalam JSON dokumen (bisa meledakkan payload 10 MB!). Tangkap event `handlePaste`/`handleDrop`, sisipkan placeholder node sementara, unggah file ke object storage (S3/R2), lalu ganti atribut `src` dengan URL permanen.
- **Anti Re-Render di React**: di TipTap, jangan letakkan tombol toolbar yang memanggil `editor.isActive('bold')` di komponen root yang sama dengan daftar besar; gunakan `useEditorState({ editor, selector })` agar toolbar hanya re-render saat state format seleksi benar-benar berubah.

## 4. Edge Cases, IME & Keamanan XSS
- **IME Composition (Jepang/Mandarin/Korea/Mobile Android)**: jangan pernah memicu mutasi transaksi paksa atau shortcut saat `event.isComposing === true` — itu akan merusak karakter yang sedang diketik.
- **Validasi Server-Side Wajib**: selalu sanitasi HTML hasil ekspor di backend (DOMPurify / ammonia) dan validasi skema JSON sebelum disimpan, terutama untuk protokol berbahaya pada link (`javascript:alert(1)`).

## 5. Standar Output
- Sajikan definisi custom Node/Extension lengkap, handler upload gambar non-base64, strategi penyimpanan JSON vs HTML, dan optimasi toolbar (`useEditorState`).
