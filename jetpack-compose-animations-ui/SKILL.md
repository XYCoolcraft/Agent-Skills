---
name: jetpack-compose-animations-ui
title: Jetpack Compose Animations, Custom Layouts & Performance
category: code
weight: 3
summary: Engineering UI Android Jetpack Compose tingkat lanjut: stability/skippability, deferring state reads, GraphicsLayer animations, Custom Layout, dan Baseline Profiles.
triggers: jetpack compose animation, compose performance, Modifier.graphicsLayer, Animatable compose, derivedStateOf, compose stability, rememberLazyListState, baseline profile compose
---
# Jetpack Compose Animations, Custom Layouts & Performance

Bangun antarmuka Android Jetpack Compose yang berjalan mulus 60–120 FPS di perangkat kelas menengah sekalipun dengan menguasai tiga fase rendering Compose (*Composition -> Layout -> Drawing*) dan menghindari rekomposisi tak perlu.

## 1. Memilih API Animasi yang Tepat & Zero-Recomposition Motion
- **State-driven sederhana**: `animateDpAsState`, `animateColorAsState`, `animateFloatAsState` dengan `spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessMedium)`.
- **Multi-properti serempak**: `updateTransition(targetState)` untuk menyinkronkan warna, skala, dan elevasi dalam satu mesin state.
- **Gesture-driven (Drag/Fling)**: gunakan `Animatable` + `pointerInput` (`detectDragGestures` / `VelocityTracker` + `animateDecay`) agar animasi meneruskan kecepatan jari pengguna secara fisik.
- **Defer State Reads ke Fase Layout/Draw**: JANGAN membaca state animasi/scroll di dalam blok Composition jika bisa ditunda ke lambda `Modifier`:
```kotlin
// BENAR: hanya memicu fase Draw (0 rekomposisi, 0 re-layout!)
Box(
    modifier = Modifier.graphicsLayer {
        translationY = offsetY.value
        alpha = alphaAnim.value
        scaleX = scaleAnim.value
        scaleY = scaleAnim.value
    }
)
// BENAR untuk posisi layout: pakai lambda offset { IntOffset(...) }, BUKAN offset(x = ..., y = ...)
```

## 2. Stabilitas Kompilator, `LazyColumn` & `derivedStateOf`
- **Stability & Strong Skipping**: jenis `List<T>` standar Kotlin bersifat *unstable* bagi compiler Compose versi lama; gunakan `kotlinx.collections.immutable.ImmutableList` atau tandai data class murni dengan `@Immutable` (hanya bila benar-benar immutable!).
- **Aturan Wajib `LazyColumn` / `LazyRow`**:
  - Selalu sediakan `key = { it.id }` dan `contentType = { it.type }` agar item komposisi di-reuse tanpa di-recreate.
  - Jangan baca `listState.firstVisibleItemIndex` langsung di Composable untuk menampilkan tombol *"Kembali ke Atas"* — bungkus dalam `remember { derivedStateOf { listState.firstVisibleItemIndex > 3 } }` agar rekomposisi hanya terjadi saat boolean berubah!
- **Custom Layout & `SubcomposeLayout`**: untuk tata letak kustom (flow tag, timeline, staggered chart), pakai `Layout(content) { measurables, constraints -> ... }` (single-pass, sangat cepat). Gunakan `SubcomposeLayout` hanya bila komposisi anak benar-benar bergantung pada ukuran hasil pengukuran elemen lain.

## 3. Benchmarking & Baseline Profiles Produksi
- Jangan ukur performa Compose pada **Debug Build** (Compose debug sangat lambat karena tidak di-R8/AOT). Selalu profil pada **Release Build** (atau `profileable`) dengan **Macrobenchmark** (`FrameTimingMetric`) dan **Layout Inspector Recomposition Counts**.
- Hasilkan **Baseline Profile** (`androidx.profileinstaller`) untuk alur startup dan scroll utama agar ART mengompilasi AOT jalur panas Compose sejak peluncuran pertama (memangkas jank awal hingga 30–40%).

## 4. Edge Cases & Failure Modes
- **Side Effects yang Salah**: jangan jalankan animasi atau network call langsung di body Composable; gunakan `LaunchedEffect(key)` untuk coroutine terikat lifecycle, `rememberCoroutineScope()` untuk aksi klik tombol, dan `DisposableEffect` untuk listener sistem.
- **Canvas Drawing**: selalu gunakan `Modifier.drawWithCache { ... }` untuk mengalokasikan `Path`, `Brush`, atau `Shader` agar tidak terjadi alokasi objek berulang di setiap frame `onDraw`.

## 5. Standar Output
- Sertakan kode Kotlin Compose dengan `Modifier.graphicsLayer` / lambda `offset`, `derivedStateOf`, `key` + `contentType` pada Lazy list, dan catatan verifikasi metrik performa Release build.
