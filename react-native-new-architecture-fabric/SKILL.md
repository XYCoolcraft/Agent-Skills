---
name: react-native-new-architecture-fabric
title: React Native New Architecture: Fabric, JSI & TurboModules
category: code
weight: 3
summary: Engineering React Native 0.76+ New Architecture: JSI sinkron tanpa JSON bridge, TurboModules Codegen, Fabric native components, Reanimated worklets, dan Hermes.
triggers: react native new architecture, fabric react native, turbomodules, jsi react native, react native codegen, reanimated worklet, hermes bytecode, nitro modules
---
# React Native New Architecture: Fabric, JSI & TurboModules

Manfaatkan penuh **New Architecture** React Native (default sejak RN 0.76+) untuk menghilangkan bottleneck JSON serialization bridge lama, mencapai startup lebih cepat dengan Hermes, dan menulis modul native sinkron berkinerja tinggi.

## 1. JSI, TurboModules & Codegen Spec
- **JSI (JavaScript Interface)** memungkinkan JavaScript (Hermes) memegang referensi langsung ke objek C++ (`HostObject`) tanpa serialisasi JSON asinkron.
- **TurboModules**: dimuat secara *lazy* saat pertama kali dipanggil (memangkas waktu cold start aplikasi secara drastis) dan divalidasi oleh **Codegen** dari spesifikasi TypeScript `Native<Name>.ts`:
```ts
import type { TurboModule } from 'react-native';
import { TurboModuleRegistry } from 'react-native';

export interface Spec extends TurboModule {
  encryptSync(plaintext: string, keyAlias: string): string;
  readBiometricSecret(promptTitle: string): Promise<string>;
}
export default TurboModuleRegistry.getEnforcing<Spec>('NativeVault');
```
- Jalankan Codegen agar header C++/ObjC++/Java otomatis terbangun dengan jaminan tipe compile-time antara JS dan kode native. Untuk performa C++ ekstrem dengan DX lebih ringkas, pertimbangkan juga **Nitro Modules** untuk library baru.

## 2. Fabric Renderer & Sinkronisasi Layout
- **Fabric** merender Shadow Tree (Yoga) di C++ bersama antara Android & iOS, mendukung **React 18/19 Concurrent Features** (`useTransition`, `Suspense`) serta pengukuran layout sinkron (`useLayoutEffect` + `measure()`) tanpa *layout jump* 1 frame seperti arsitektur lama.
- **Custom Fabric Native Component**: definisikan `NativeComponent.ts` dengan `codegenNativeComponent<NativeProps>('CustomMapView')` menggunakan tipe Codegen eksplisit (`DirectEventHandler`, `BubblingEventHandler`, `Int32`, `Float`, `WithDefault`).

## 3. Animasi UI-Thread (Reanimated + Gesture Handler) & List Virtualization
- Pindahkan seluruh animasi dan gesture interaktif ke UI Thread menggunakan **Reanimated 3/4 Worklets** (`useSharedValue`, `useAnimatedStyle`, `Gesture.Pan()`) agar tetap 60–120 FPS meskipun JS thread sedang sibuk memproses respons API.
- **List Besar**: ganti `FlatList` dengan **FlashList** (`@shopify/flash-list` dengan `estimatedItemSize` akurat) atau `LegendList` untuk recycling view native yang menghilangkan area kosong (*blank cells*) saat scroll cepat.
- **Key-Value Storage Cepat**: ganti `AsyncStorage` dengan **MMKV** (`react-native-mmkv` berbasis JSI sinkron, ~30x lebih cepat) dan gunakan **Expo SecureStore / Keychain** untuk rahasia terenkripsi.

## 4. Edge Cases, Threading & Debugging
- **Jangan Panggil Synchronous TurboModule untuk I/O Lambat**: method sinkron JSI memblokir JS thread; gunakan panggilan sinkron hanya untuk operasi memori/kripto < 1ms, dan tetap kembalikan `Promise` di background thread untuk disk/network/biometrik.
- **Interop Layer**: bila sebagian library pihak ketiga belum dimigrasi ke Fabric/TurboModule, pastikan `newArchEnabled=true` tetap berjalan melalui *Automatic Interop Layer*, namun audit library lama yang memakai `UIManager.dispatchViewManagerCommand` atau `findNodeHandle`.

## 5. Standar Output
- Sertakan spesifikasi Codegen TypeScript (`Native*.ts`), registrasi native (Kotlin/Swift/ObjC++), pola animasi UI-thread Reanimated, dan checklist migrasi kompatibilitas New Architecture.
