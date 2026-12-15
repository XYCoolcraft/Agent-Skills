---
name: ios-swiftui-native
title: Aplikasi iOS Native (Swift & SwiftUI)
category: code
weight: 3
summary: SwiftUI, @Observable, Swift Concurrency async/await, SwiftData, Human Interface Guidelines Apple.
triggers: swiftui, swift, ios app, aplikasi ios, xcode, swiftdata, uikit, apple hig
---
# Pengembangan Aplikasi iOS Native dengan Swift & SwiftUI

Bangun aplikasi iOS yang terasa benar-benar native mengikuti Apple Human Interface Guidelines (HIG), aman memori, dan bersih menggunakan Swift modern.

## 1. Manajemen State & Concurrency Modern
- Gunakan macro `@Observable` (iOS 17+) untuk ViewModel/Store, `@State` untuk kepemilikan lokal, dan `@Environment` untuk injeksi dependensi bersih.
- Gunakan **Swift Concurrency (`async/await`, `Task`, `.task {}`)** dengan `@MainActor` pada pembaruan UI—`.task` otomatis membatalkan permintaan jaringan saat View hilang dari layar!
- Pisahkan lapisan jaringan (`URLSession` + `Codable` DTO) dan persistensi (`SwiftData` / `Keychain` untuk token sensitif).

## 2. Desain Native Apple & Kualitas
- Manfaatkan komponen sistem (`NavigationStack`, `TabView`, `.searchable`, `.refreshable`, `.sheet`, SF Symbols) agar otomatis mendukung Dynamic Type, VoiceOver, Dark Mode, dan Haptics.
- Hindari memuat logika berat di dalam `body` View; pecah subview kecil agar diffing SwiftUI tetap cepat dan `@Preview` mudah diuji pada berbagai ukuran iPhone.
