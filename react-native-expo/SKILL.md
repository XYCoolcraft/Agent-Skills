---
name: react-native-expo
title: React Native & Expo Mobile App
category: code
weight: 3
summary: Expo Router, FlatList/FlashList, Reanimated, SecureStore, izin native, EAS Build.
triggers: react native, expo, expo router, eas build, reanimated, asyncstorage, aplikasi react native
---
# Pengembangan Aplikasi Mobile dengan React Native & Expo

Bangun aplikasi iOS dan Android yang responsif, terasa native, hemat baterai, dan mudah dirilis lewat alur Expo modern.

## 1. Arsitektur, Navigasi & Penyimpanan Aman
- Gunakan **Expo Router** (file-based routing dengan typed routes & deep link otomatis).
- **Penyimpanan**: pakai `expo-secure-store` untuk token autentikasi/rahasia (JANGAN `AsyncStorage` untuk token sensitif!); `MMKV` atau SQLite untuk data lokal cepat.
- Tangani keyboard dan area aman dengan `SafeAreaProvider`/`SafeAreaView` dan `KeyboardAvoidingView` (perhatikan perbedaan perilaku `padding` iOS vs `height` Android).

## 2. Kinerja Daftar & Animasi Native
- Daftar panjang wajib memakai `FlatList` (dengan `keyExtractor`, `removeClippedSubviews`, memoized item) atau `@shopify/flash-list` — hindari `.map()` di dalam `ScrollView`.
- Untuk animasi 60fps bebas lag JS thread, gunakan `react-native-reanimated` + `react-native-gesture-handler` (berjalan di UI thread).
- Uji pada perangkat nyata / emulator Android & iOS, cek izin runtime (`Camera`, `Location`, `Notifications`), dan siapkan profil `eas.json` (`development`, `preview`, `production`).
