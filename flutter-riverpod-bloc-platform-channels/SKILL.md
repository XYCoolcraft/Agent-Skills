---
name: flutter-riverpod-bloc-platform-channels
title: Flutter Riverpod, BLoC & Native Platform Channels
category: code
weight: 3
summary: Arsitektur Flutter skala produksi: Riverpod AsyncNotifier, BLoC concurrency transformers, Pigeon type-safe Platform Channels, dan Isolates anti-jank.
triggers: flutter riverpod, flutter bloc, AsyncNotifier, platform channel flutter, MethodChannel, pigeon flutter, flutter isolate, EventChannel
---
# Flutter Riverpod, BLoC & Native Platform Channels

Rancang aplikasi Flutter yang terstruktur rapi, mudah diuji unit, bebas frame drop (*jank* 16ms/8ms), dan terintegrasi bersih dengan SDK native Android (Kotlin) serta iOS (Swift).

## 1. Riverpod v2+ (Codegen & `AsyncNotifier`) vs BLoC
- **Riverpod (`@riverpod` + `AsyncNotifier`)**: ideal untuk komposisi dependensi reaktif, auto-dispose cache, dan state async yang ringkas:
  - Gunakan `ref.watch(provider.select((s) => s.total))` agar widget hanya rebuild saat field spesifik berubah.
  - Gunakan `ref.read(...)` hanya di dalam event handler (`onPressed`), **JANGAN** di dalam `build()`.
  - Gunakan `ref.listen(...)` untuk side effect satu kali (menampilkan `SnackBar`, navigasi setelah sukses).
- **BLoC (`flutter_bloc`)**: unggul untuk tim besar yang membutuhkan disiplin arsitektur ketat *Event -> Transformer -> State* dan audit transisi melalui `BlocObserver`.
  - Manfaatkan `bloc_concurrency`: pakai `restartable()` untuk event pencarian (membatalkan request lama otomatis), `droppable()` untuk mencegah double-tap tombol pembayaran, dan `sequential()` untuk antrean transaksi berurutan.

## 2. Type-Safe Native Bridge dengan Pigeon & Platform Channels
- Hindari `MethodChannel` string/Map mentah yang rawan typo nama method dan runtime cast error di produksi. Gunakan **Pigeon** (`@HostApi()` & `@FlutterApi()`) untuk men-generate kode bridge type-safe di Dart, Kotlin, dan Swift sekaligus.
- Bila memakai `MethodChannel` / `EventChannel` langsung:
  - Di sisi Android (Kotlin), jalankan operasi I/O/berat di `CoroutineScope(Dispatchers.IO)` lalu kembalikan `result.success(...)` di `Dispatchers.Main` (memanggil `result` dari background thread bisa crash atau melanggar kontrak Flutter Engine).
  - Gunakan `EventChannel` untuk stream berkelanjutan (sensor BLE, lokasi GPS, status baterai) dan wajib bersihkan listener di `onCancel`.
```dart
// Contoh AsyncNotifier dengan autoDispose & cancel token
@riverpod
class OrderDetail extends _$OrderDetail {
  @override
  Future<Order> build(String orderId) async {
    final cancelToken = CancelToken();
    ref.onDispose(cancelToken.cancel);
    return ref.watch(orderRepoProvider).fetchById(orderId, cancelToken: cancelToken);
  }
}
```

## 3. Performa Rendering & Dart Isolates
- **Komputasi Berat ke `Isolate.run()`**: parsing JSON > 50 KB, enkripsi, kompresi gambar, atau pengolahan CSV di main isolate akan menjatuhkan FPS di bawah 60. Pindahkan dengan `final parsed = await Isolate.run(() => decodeHeavyJson(rawBytes));`.
- **Optimasi Widget Tree**: gunakan `const` constructor seluas mungkin, hindari fungsi helper yang mengembalikan `Widget` (buat `StatelessWidget` terpisah agar `Element` tree dan `select()` bekerja optimal), dan isolasi animasi cepat dengan `RepaintBoundary`.

## 4. Edge Cases & Testing
- **Memory Leak `TextEditingController` / `StreamSubscription`**: selalu dispose controller dan batalkan subscription di `State.dispose()` atau `ref.onDispose(...)`.
- **Unit Testing Tanpa UI**: uji `ProviderContainer(overrides: [...])` (Riverpod) atau `blocTest` (BLoC) secara deterministik dengan mock repository sebelum menyentuh widget test.

## 5. Standar Output
- Sajikan arsitektur state (Riverpod `AsyncNotifier` atau BLoC + `bloc_concurrency`), definisi kontrak Pigeon/Channel (Dart + Kotlin + Swift), serta penggunaan `Isolate.run` bila ada pekerjaan CPU-bound.
