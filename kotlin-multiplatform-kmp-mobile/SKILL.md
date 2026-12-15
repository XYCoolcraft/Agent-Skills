---
name: kotlin-multiplatform-kmp-mobile
title: Kotlin Multiplatform (KMP) & Compose Multiplatform
category: code
weight: 3
summary: Arsitektur lintas platform Android & iOS dengan KMP: commonMain shared logic, expect/actual, Ktor, SQLDelight/Room KMP, SKIE/KMP-NativeCoroutines, dan Compose MP.
triggers: kotlin multiplatform, kmp mobile, compose multiplatform, expect actual kotlin, sqldelight kmp, ktor client kmp, skie kotlin, commonMain
---
# Kotlin Multiplatform (KMP) & Compose Multiplatform

Bagikan logika bisnis, networking, database lokal, dan (opsional) UI secara native ke Android dan iOS dengan **Kotlin Multiplatform (KMP)** tanpa mengorbankan performa native maupun ergonomi Swift/Kotlin.

## 1. Struktur Source Sets & `expect` / `actual` yang Minimalis
- Pisahkan kode ke `commonMain` (90% domain, repository, ViewModel/state machine, DTO, validasi), `androidMain`, dan `iosMain`.
- Gunakan `expect`/`actual` **hanya untuk primitif platform tipis** (mis. factory driver database, HTTP engine, secure keychain, UUID/logger). Untuk dependensi kompleks, lebih bersih definisikan `interface` di `commonMain` lalu injeksikan implementasi platform via DI (**Koin** atau **kotlin-inject**).
```kotlin
// commonMain
expect fun createHttpClientEngine(): HttpClientEngine

// androidMain
actual fun createHttpClientEngine(): HttpClientEngine = OkHttp.create()

// iosMain
actual fun createHttpClientEngine(): HttpClientEngine = Darwin.create()
```

## 2. Stack Inti Produksi `commonMain`
- **Networking**: **Ktor Client** (`ContentNegotiation` + `kotlinx.serialization`) dengan engine native `OkHttp` (Android) dan `Darwin` (iOS) agar otomatis menghormati proxy sistem, TLS pinning, dan ATS iOS.
- **Database Lokal**: **Room KMP** atau **SQLDelight** (SQL type-safe yang di-compile saat build) dengan reaktif `Flow<List<T>>` yang langsung memberi makan UI.
- **Date/Time & Settings**: `kotlinx-datetime` (hindari `java.time` di `commonMain`) dan `multiplatform-settings` untuk key-value ringan.
- **UI Strategy**: pilih antara (a) **Shared Logic + Native UI** (Jetpack Compose di Android + SwiftUI di iOS untuk nuansa platform 100% autentik) atau (b) **Compose Multiplatform** untuk berbagi UI penuh lintas Android/iOS/Desktop dengan Material 3 / Cupertino adaptive components.

## 3. Interop Swift yang Ergonomis (SKIE / Coroutines / Sealed Classes)
- Objective-C header bawaan Kotlin mengubah `sealed class` menjadi hierarki kelas biasa dan menghilangkan dukungan `async/await` + pembatalan `Flow` yang rapi di Swift.
- **Wajib Pasang SKIE (Touchlab)** atau **KMP-NativeCoroutines**: SKIE otomatis mengonversi `sealed class` Kotlin menjadi Swift `enum` dengan associated values (mendukung `switch` exhaustive), `suspend fun` menjadi Swift `async throws`, dan `StateFlow` menjadi `AsyncSequence` (`for await state in viewModel.uiState`).
- **Pembatalan Lifecycle di iOS**: selalu tutup `CoroutineScope` ViewModel di `onDisappear`/deinit Swift agar collector tidak bocor di memori iOS.

## 4. Edge Cases, Threading & Build Performance
- **Kotlin/Native Memory Model**: pastikan proyek memakai **New Memory Manager** (default Kotlin 1.7.20+, tidak ada lagi `freeze()`), namun tetap pastikan mutasi state UI dikirim di `Dispatchers.Main`.
- **Distribusi XCFramework**: ekspor modul shared ke iOS sebagai **XCFramework** (atau Swift Package Manager binary) untuk CI terpisah agar developer iOS tidak perlu menjalankan Gradle di setiap build Xcode lokal.
- **Ukuran Binary iOS**: aktifkan `isStatic = true` pada framework (bila tidak memakai dynamic linking) dan hindari mengekspor dependensi transitif yang tidak perlu lewat `export(...)` di Gradle.

## 5. Standar Output
- Sertakan struktur Gradle `build.gradle.kts` KMP, contoh `commonMain` repository (Ktor + Serialization + Flow), pola `expect`/`actual` atau DI, serta cara konsumsi aman dari SwiftUI.
