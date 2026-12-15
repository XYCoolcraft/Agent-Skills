---
name: android-native-kotlin
title: Aplikasi Android native (Kotlin, Jetpack Compose)
category: code
weight: 3
summary: Arsitektur MVVM, Compose, navigasi, jaringan, penyimpanan, izin, build Gradle.
triggers: android, kotlin, jetpack compose, apk, aplikasi android, android studio, gradle, aplikasi native, app android, room database, retrofit, okhttp, material 3, android native
---
# Pengembangan Aplikasi Android Native (Kotlin + Jetpack Compose)

Bangun aplikasi Android modern yang ringan, stabil, aman dari kebocoran memori, dan mengikuti *Android Architecture Guide* resmi Google.

## 1. Arsitektur & Struktur Paket (MVVM + UDF)
Pisahkan tanggung jawab secara tegas dalam satu arah aliran data (*Unidirectional Data Flow*):
```text
app/src/main/java/com/domain/app/
├── data/
│   ├── local/        # Room Entity, DAO, AppDatabase, DataStore
│   ├── remote/       # Retrofit API, DTO, OkHttp Interceptor
│   └── repository/   # Implementasi Repository (Single Source of Truth)
├── domain/           # Model bersih & UseCase (opsional untuk logika kompleks)
├── ui/
│   ├── theme/        # Material 3 Color, Typography, Shape
│   ├── components/   # Komponen Compose reusable
│   ├── navigation/   # NavHost & Type-safe Routes
│   └── screens/<fitur>/  # Screen.kt + ViewModel.kt + UiState.kt
└── MainActivity.kt
```
- **UiState imutabel**: gunakan `StateFlow<UiState>` di `ViewModel` (`asStateFlow()`), kumpulkan di UI memakai `collectAsStateWithLifecycle()`.
- **Efek satu kali** (snackbar, navigasi): gunakan `Channel` + `receiveAsFlow()` atau state yang di-consume, bukan `SharedFlow` tanpa buffer.

## 2. Praktik Terbaik Jetpack Compose & Material 3
- **State Hoisting**: pisahkan *stateful* `FeatureRoute(viewModel)` dan *stateless* `FeatureScreen(state, onAction)` agar mudah dipratinjau (`@Preview`) dan diuji.
- **Kinerja Rekomposisi**:
  - Gunakan `key = { it.id }` dan `contentType` pada `LazyColumn` / `LazyRow`.
  - Hindari alokasi objek berat atau kalkulasi berulang langsung di tubuh `@Composable`; bungkus dengan `remember` / `derivedStateOf`.
  - Gunakan `Modifier` sebagai parameter opsional pertama dengan default `Modifier`.
- **Edge-to-Edge & Insets**: aktifkan `enableEdgeToEdge()` di `MainActivity` dan hormati `Scaffold` `innerPadding` serta `imePadding()` / `navigationBarsPadding()` agar konten tidak tertutup status bar atau keyboard.

## 3. Jaringan, Penyimpanan & Izin
- **Coroutines**: gunakan `viewModelScope.launch`, pindahkan I/O ke `Dispatchers.IO`, dan jangan pernah menelan `CancellationException`.
- **Jaringan**: Retrofit + OkHttp + Kotlinx Serialization (atau Moshi), pasang timeout eksplisit (`connectTimeout`, `readTimeout`), pisahkan DTO dari model domain, dan tangani offline/timeout dengan sealed `Result`.
- **Penyimpanan**: Room untuk data relasional terstruktur (selalu sediakan migrasi skema, hindari `fallbackToDestructiveMigration` di produksi), Preferences DataStore untuk pengaturan ringan, dan EncryptedSharedPreferences / Keystore untuk token sensitif.
- **Izin Runtime**: minta izin hanya saat konteks fitur dibutuhkan (`rememberLauncherForActivityResult`), jelaskan alasannya jika ditolak, dan hormati perubahan Android 13–15 (Photo Picker, `POST_NOTIFICATIONS`).

## 4. Build Gradle & Daftar Periksa Rilis
- Pakai Version Catalog (`gradle/libs.versions.toml`), aktifkan R8/ProGuard (`isMinifyEnabled = true`, `isShrinkResources = true`) pada `release` build, dan siapkan `proguard-rules.pro` untuk DTO/Serialization.
- Jangan pernah hardcode API key atau keystore password di repo; baca dari `local.properties` atau environment variable CI.
- Verifikasi: `./gradlew testDebugUnitTest assembleDebug` lulus tanpa warning kritis, rotasi layar tidak mereset state, dan mode gelap/terang terbaca rapi.
