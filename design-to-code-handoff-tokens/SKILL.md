---
name: design-to-code-handoff-tokens
title: Design-to-Code Handoff, Figma Variables & Token Pipeline
category: code
weight: 3
summary: Pipeline otomatisasi Design-to-Code produksi: arsitektur 3-tier W3C Design Tokens (DTCG), Style Dictionary v4 ke CSS/iOS/Android, dan Figma Code Connect.
triggers: design to code, design tokens pipeline, style dictionary, dtcg tokens, figma variables sync, figma code connect, tokens studio, token architecture
---
# Design-to-Code Handoff, Figma Variables & Token Pipeline

Hilangkan jurang antara Figma dan repositori produksi melalui pipeline **Design Tokens** otomatis berbasis standar **W3C DTCG** (*Design Tokens Community Group*), sehingga perubahan warna, radius, atau spacing di Figma mengalir ke Web, iOS, dan Android via Pull Request teruji.

## 1. Arsitektur 3-Tier Design Tokens (Wajib Terpisah!)
Jangan pernah mengikat warna primitif langsung ke komponen UI! Pisahkan menjadi 3 lapisan:
1. **Tier 1 — Primitive / Reference Tokens**: nilai mentah tanpa makna UI (`color.blue.600 = #2563eb`, `space.4 = 16px`, `radius.md = 8px`).
2. **Tier 2 — Semantic / Alias Tokens**: memetakan maksud dan mendukung multi-tema/brand (`color.bg.surface`, `color.text.primary`, `color.border.focus`, `color.status.danger.bg` -> `{color.red.50}` di Light, `{color.red.950}` di Dark).
3. **Tier 3 — Component Tokens (Opsional & Hemat)**: hanya bila komponen butuh override khusus di luar semantik umum (`button.primary.bg`, `input.height.md`).

## 2. Format W3C DTCG & Kompilasi Style Dictionary v4
- Simpan token dalam JSON standar W3C (`$value`, `$type`, `$description`) hasil ekspor Figma Variables REST API / Tokens Studio:
```json
{
  "color": {
    "action": {
      "primary": {
        "$type": "color",
        "$value": "{color.brand.600}",
        "$description": "Latar tombol aksi utama"
      }
    }
  }
}
```
- Kompilasi dengan **Style Dictionary v4** menjadi artefak multi-platform dalam satu perintah CI:
  - **Web**: `tokens.css` (CSS Custom Properties + `@theme` Tailwind v4) + `tokens.d.ts`.
  - **iOS**: `DesignTokens.swift` (`Color` / `CGFloat` SwiftUI).
  - **Android**: `DesignTokens.kt` (`Color` / `Dp` Jetpack Compose).

## 3. Handoff Komponen & Figma Code Connect
- **Keselarasan API Prop**: nama prop di Figma Component Properties (mis. `variant: primary | secondary`, `size: sm | md | lg`, `disabled: boolean`) **harus 1-to-1** dengan props TypeScript komponen di repositori.
- **Figma Code Connect**: hubungkan komponen Figma ke kode nyata (`@figma/code-connect`) agar di Figma Dev Mode, engineer melihat cuplikan `<Button variant="primary" size="md">` dari design system tim sendiri — bukan CSS absolut generik hasil auto-generate!
- **Checklist Handoff Wajib Sebelum Sprint**: selain tampilan default desktop, spesifikasi desain wajib menyertakan: (1) seluruh state interaktif (*hover, focus-visible, active, disabled, loading, error, empty*), (2) perilaku responsive (375px / 768px / 1280px), (3) penanganan teks panjang/overflow/truncation, dan (4) urutan fokus keyboard + teks alternatif.

## 4. Governance & Breaking Change Control
- Jalankan **Token Diff Check** di PR otomatis (GitHub Actions): hapus atau rename token semantik dianggap *breaking change* (major version bump), dan berikan periode depresiasi dengan alias sebelum dihapus.

## 5. Standar Output
- Sertakan struktur folder 3-tier JSON DTCG, konfigurasi Style Dictionary v4 multi-platform (CSS/Swift/Kotlin), contoh pemetaan Figma Code Connect, dan checklist review handoff.
