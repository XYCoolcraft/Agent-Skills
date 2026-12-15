---
name: micro-interactions-haptic-ux
title: Micro-Interactions, Spring Physics & Haptic Feedback UX
category: code
weight: 3
summary: Desain & implementasi micro-interactions responsif: kurva spring fisika, optimisme klik instan, Web Vibration / native Haptics, tactile audio cues, dan reduced motion.
triggers: micro-interactions, micro interactions, haptic ux, spring physics ui, navigator.vibrate, tactile feedback, button press animation, ui feedback
---
# Micro-Interactions, Spring Physics & Haptic Feedback UX

Rancang detail interaksi mikro (tombol submit, toggle switch, pull-to-refresh, swipe-to-archive, copy-to-clipboard, validasi input) yang memberikan umpan balik instan dalam < 100ms dan membuat produk terasa hidup, presisi, serta dapat dipercaya.

## 1. Empat Bagian Micro-Interaction & Anggaran Waktu Persepsi
Setiap micro-interaction terdiri dari: **Trigger** (aksi user/sistem) -> **Rules** (logika state) -> **Feedback** (visual/haptik/audio) -> **Loops & Modes** (transisi state selesai/error).
- **< 100ms**: terasa instan (efek tekan tombol `:active { transform: scale(0.97); }`, toggle switch, highlight hover).
- **150–300ms**: transisi state terstruktur (expand accordion, munculnya toast/popover, morf ikon copy -> centang).
- **> 400ms**: terasa lambat untuk interaksi rutin — hanya untuk transisi layar penuh atau konfirmasi seremonial (pembayaran berhasil).

## 2. Fisika Pegas (Spring Physics) & Interupsi Mulus
- Hindari kurva `linear` atau `ease-in-out` kaku untuk komponen yang sering ditekan berulang. Gunakan parameter pegas terkalibrasi:
  - **Snappy UI (tombol, toggle, tab indicator)**: `stiffness: 500, damping: 35, mass: 1` (cepat, nyaris tanpa pantulan berlebih).
  - **Organic Reveal (drawer, bottom sheet, modal)**: `stiffness: 320, damping: 30, mass: 0.9`.
  - **Playful Accent (like heart, badge unlock)**: `stiffness: 420, damping: 18` (sedikit overshoot yang menyenangkan).
- **State Transisi Tombol Aksi**: rancang 4 state visual dengan lebar tombol terjaga (anti-jitter): `Idle` -> `Loading` (spinner halus + `aria-busy="true"`, tunda tampilkan spinner 150ms bila request biasanya < 150ms agar tidak berkedip!) -> `Success` (centang 1.2 detik) -> `Error` (shake horizontal pendek ±4px, 240ms).

## 3. Haptic Feedback Lintas Platform (Web, iOS, Android)
- **Web (Android Chrome)**: gunakan `navigator.vibrate?.(pattern)` secara halus hanya di dalam event user gesture:
  - Tap/Selection ringan: `10` ms.
  - Sukses konfirmasi: `[12, 40, 18]` ms.
  - Error/batas mentok: `[20, 30, 20, 30, 20]` ms.
  - (Catatan: Safari iOS tidak mendukung `navigator.vibrate`; jangan jadikan haptik sebagai satu-satunya sinyal feedback!).
- **Native / Hybrid (SwiftUI / Android / Capacitor / RN)**: petakan semantik ke generator OS — **iOS** (`UIImpactFeedbackGenerator(.light/.medium)`, `UINotificationFeedbackGenerator(.success/.error)`, `UISelectionFeedbackGenerator`), **Android** (`HapticFeedbackConstants.CONFIRM`, `REJECT`, `CLOCK_TICK`).
- **Tactile Restraint**: terlalu banyak getaran/animasi pada setiap aksi kecil menimbulkan kelelahan sensorik (*sensory fatigue*). Cadangkan haptik dan selebrasi visual hanya untuk momen bernilai tinggi (transaksi sukses, penghapusan permanen, snap ke detent).

## 4. Aksesibilitas & Edge Cases
- Hormati `@media (prefers-reduced-motion: reduce)`: ganti animasi translasi/shake/bounce dengan perubahan `opacity` atau warna instan, namun pertahankan indikator state yang jelas (teks/ikon/border).
- Pastikan animasi fokus keyboard (`:focus-visible`) tajam dan konsisten, tidak pernah dihapus dengan `outline: none` tanpa pengganti kontras tinggi.

## 5. Standar Output
- Sertakan spesifikasi 4 state (Idle/Loading/Success/Error), parameter spring/CSS easing, helper haptik lintas platform dengan feature detection, dan aturan `prefers-reduced-motion`.
