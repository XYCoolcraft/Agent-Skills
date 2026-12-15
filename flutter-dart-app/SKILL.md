---
name: flutter-dart-app
title: Aplikasi Cross-Platform Flutter & Dart
category: code
weight: 3
summary: Arsitektur feature-first, Riverpod/Bloc, GoRouter, Material 3 adaptif, performa frame 60/120fps.
triggers: flutter, dart, riverpod, flutter bloc, gorouter, pubspec, widget flutter, aplikasi flutter
---
# Pengembangan Aplikasi Mobile & Multi-Platform dengan Flutter

Bangun aplikasi Flutter yang mulus 60/120fps, bersih secara arsitektur, aman terhadap null-safety, dan adaptif di Android maupun iOS.

## 1. Arsitektur Feature-First & State Management
- Strukturkan per fitur (`lib/features/<fitur>/{data,domain,presentation}`) + `lib/core/` (tema, router, network client, utilitas).
- Gunakan **Riverpod** (atau **Bloc**) untuk memisahkan logika bisnis dari UI; hindari menaruh HTTP call langsung di `StatefulWidget.initState()`.
- Navigasi deklaratif dengan **GoRouter** lengkap dengan redirect autentikasi dan deep-linking.

## 2. Kinerja Widget & Kualitas UI
- Pakai `const` constructor seluas mungkin untuk mencegah rebuild widget statis.
- Gunakan `ListView.builder` / `SliverList` untuk daftar panjang (jangan `SingleChildScrollView` + `Column` untuk ratusan item).
- Pindahkan komputasi JSON/parsing berat ke `Isolate.run()` agar animasi tidak *jank*.
- Selalu `dispose()` semua `TextEditingController`, `AnimationController`, dan `StreamSubscription`.
- Gunakan `ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(...))`, hormati `SafeArea`, dan verifikasi dengan `flutter analyze` + `flutter test`.
