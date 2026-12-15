---
name: code-editors-monaco-codemirror6
title: Embedded Code Editors: Monaco Editor & CodeMirror 6
category: code
weight: 3
summary: Integrasi editor kode di browser: CodeMirror 6 modular extensions/Lezer vs Monaco Editor workers/TypeScript IntelliSense, LSP, diagnostics, dan ukuran bundle.
triggers: monaco editor, codemirror 6, codemirror6, lezer parser, monaco web worker, editorview codemirror, monaco typescript, browser code editor
---
# Embedded Code Editors: Monaco Editor & CodeMirror 6

Sematkan editor kode berkualitas IDE (SQL console, JSON/YAML config editor, playground kode, diff viewer) di web dengan pilihan engine tepat antara **CodeMirror 6** dan **Monaco Editor** tanpa merusak LCP atau aksesibilitas mobile.

## 1. Memilih Engine: CodeMirror 6 vs Monaco Editor
- **CodeMirror 6**: ukuran inti jauh lebih kecil (~100–250 KB), mendukung **mobile/touch/screen-reader** dengan sangat baik, arsitektur *immutable state + functional extensions* super bersih, parser inkremental **Lezer** cepat. Ideal untuk editor teks/SQL/JSON/Markdown tertanam di SaaS dan dashboard.
- **Monaco Editor**: inti VS Code di browser (~2–4 MB + workers), dilengkapi **TypeScript/JS/CSS/JSON IntelliSense**, *hover tooltips*, *peek definition*, dan *multi-file models* out-of-the-box. Ideal untuk web IDE penuh, playground TypeScript, dan diff viewer desktop. (Catatan: Monaco tidak resmi mendukung browser mobile).

## 2. Arsitektur Produksi CodeMirror 6
- Gunakan `Compartment` untuk mengubah konfigurasi secara dinamis (tema dark/light, bahasa, read-only) tanpa menghancurkan dan membuat ulang `EditorView`:
```ts
import { EditorState, Compartment } from '@codemirror/state';
import { EditorView, keymap } from '@codemirror/view';
import { sql, PostgreSQL } from '@codemirror/lang-sql';
import { linter, type Diagnostic } from '@codemirror/lint';

const themeComp = new Compartment();
const view = new EditorView({
  state: EditorState.create({
    doc: initialSql,
    extensions: [
      sql({ dialect: PostgreSQL, schema: tableSchema }),
      themeComp.of(darkTheme),
      linter(customSqlLinter, { delay: 400 }),
    ],
  }),
  parent: containerEl,
});
// Ganti tema tanpa reset cursor/undo history:
view.dispatch({ effects: themeComp.reconfigure(lightTheme) });
```
- **Sinkronisasi React/Vue**: jangan panggil `view.dispatch` untuk menimpa seluruh `doc` setiap kali prop `value` berubah jika nilai sudah sama (`if (nextValue !== view.state.doc.toString())`) — itu akan mereset posisi kursor dan undo stack!

## 3. Arsitektur Produksi Monaco Editor
- **Wajib Konfigurasi Web Workers (`MonacoEnvironment.getWorker`)**: tanpa worker terpisah untuk `json`, `css`, `html`, `ts`, dan `editor`, Monaco akan menjalankan tokenisasi & type-checking di main thread sehingga browser membeku! Di Vite, impor worker dengan akhiran `?worker` (`import tsWorker from 'monaco-editor/esm/vs/language/typescript/ts.worker?worker'`).
- **Dynamic Import (`React.lazy`)**: jangan pernah masukkan Monaco ke bundle awal halaman; muat lazy hanya saat tab/drawer editor dibuka.
- **JSON Schema Validation**: daftarkan skema JSON kustom via `monaco.languages.json.jsonDefaults.setDiagnosticsOptions({ validate: true, schemas: [...] })` untuk autocomplete dan validasi konfigurasi instan.
- **Model Cleanup**: panggil `model.dispose()` dan `editor.dispose()` saat unmount, atau simpan `ITextModel` per tab URI (`monaco.Uri.parse('file:///query.sql')`) agar undo history tetap terjaga saat berpindah tab.

## 4. Edge Cases & Integrasi LSP
- Untuk bahasa selain JS/TS/JSON/CSS (Python, Go, Rust, SQL kustom), hubungkan Monaco/CodeMirror ke Language Server (LSP) melalui WebSocket JSON-RPC (`monaco-languageclient` atau `@codemirror/lsp-client`).
- Tangani `ResizeObserver` pada kontainer Monaco dengan `automaticLayout: false` + pemanggilan `editor.layout()` yang di-throttle agar tidak memicu polling 100ms internal.

## 5. Standar Output
- Jelaskan pilihan engine (CM6 vs Monaco) sesuai kebutuhan mobile & bundle, sertakan setup worker (Monaco) atau `Compartment` (CM6), skema autocomplete/linting, dan cleanup lifecycle.
