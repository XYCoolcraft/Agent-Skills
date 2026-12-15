---
name: zig-systems-programming-prod
title: Zig Systems Programming, Explicit Allocators & C Interop
category: code
weight: 3
summary: Pengembangan perangkat lunak sistem dengan Zig: explicit Allocator (Arena/GPA/FixedBuffer), comptime metaprogramming, error unions, C ABI interop, dan cross-compilation.
triggers: zig lang, ziglang, zig build, zig allocator, comptime zig, arena allocator zig, zig c interop, systems programming zig
---

# Zig Systems Programming, Explicit Allocators & C Interop

**Zig** adalah bahasa pemrograman sistem modern tanpa hidden control flow, tanpa hidden memory allocation, dengan **comptime metaprogramming**, **integrasi C ABI tingkat pertama**, dan toolchain cross-compilation tunggal yang sangat kuat untuk membangun CLI, proxy, database engine, parser berkecepatan tinggi, hingga embedded firmware.

## 1. Disiplin Explicit Allocator (Zero Hidden Allocations)
Di Zig, setiap fungsi yang mengalokasikan memori di heap WAJIB menerima parameter `allocator: std.mem.Allocator`. Pilih strategi alokasi sesuai pola siklus hidup:
- **`std.heap.GeneralPurposeAllocator` (Debug/Test)**: Mendeteksi *memory leak*, *double free*, dan *use-after-free* secara otomatis saat pengujian!
- **`std.heap.ArenaAllocator` (Per-Request / Per-Frame)**: Alokasikan seluruh objek sementara selama 1 HTTP request atau 1 fase parsing dari arena, lalu bebaskan semuanya sekaligus dalam **O(1)** lewat `defer arena.deinit()` tanpa overhead `free` satu per satu!
- **`std.heap.FixedBufferAllocator` (Stack / Embedded / Zero-Heap)**: Mengalokasikan dari buffer statis di stack tanpa menyentuh OS allocator sama sekali (latensi deterministik, aman untuk real-time/kernel).
- **`std.heap.c_allocator` / `smp_allocator`**: Untuk throughput tinggi multi-threaded pada build `ReleaseFast`.

```zig
const std = @import("std");

pub fn handleRequest(base_alloc: std.mem.Allocator, raw: []const u8) ![]u8 {
    var arena = std.heap.ArenaAllocator.init(base_alloc);
    defer arena.deinit(); // Bebaskan seluruh alokasi sementara saat fungsi keluar
    const alloc = arena.allocator();

    const parsed = try std.json.parseFromSliceLeaky(Payload, alloc, raw, .{});
    // Kembalikan hanya hasil akhir memakai base_alloc (kepemilikan jelas!)
    return std.fmt.allocPrint(base_alloc, "ok:{s}", .{parsed.id});
}
```

## 2. Error Handling, `defer`/`errdefer` & `comptime`
- **Tidak Ada Exception Tersembunyi**: Semua kegagalan direpresentasikan sebagai *Error Union* (`!T`) dan dipropagasikan eksplisit dengan `try` atau ditangani dengan `catch`.
- **Resource Safety dengan `errdefer`**: Saat menginisialisasi beberapa resource berurutan (buka file -> alokasi buffer -> inisialisasi socket), pasang **`errdefer allocator.free(buf)`** tepat setelah setiap alokasi agar jika langkah berikutnya gagal, resource sebelumnya otomatis dibersihkan tanpa kebocoran!
- **`comptime` Menggantikan Macro C**: Gunakan `comptime` untuk generics bertipe ketat, validasi tabel konstan pada compile-time, dan zero-cost reflection (`@typeInfo`) tanpa preprocessor C yang rapuh.

## 3. C Interop & Build System (`build.zig`)
- **Seamless C Import**: Impor header C langsung via `@cImport({ @cInclude("sqlite3.h"); })` dan kompilasi source C/C++ bersamaan di `build.zig` tanpa CMake/Make!
- **Cross-Compilation Satu Perintah**:
```bash
# Build static binary Linux musl (ARM64/x86_64) dari OS mana saja
zig build -Dtarget=x86_64-linux-musl -Doptimize=ReleaseSafe
# Jalankan unit test dengan leak detector std.testing.allocator
zig build test --summary all
```
- **Pilih Mode Optimasi Produksi**: Utamakan **`ReleaseSafe`** untuk layanan jaringan/keamanan (tetap cepat namun mempertahankan *bounds checking* dan *integer overflow checking* agar tidak rentan buffer overflow!). Gunakan `ReleaseFast` hanya pada hot loop terverifikasi ketat.

## 4. Failure Modes & Mitigasi
- **Dangling Slice / Pointer ke Stack Lokal**: Mengembalikan slice `[]const u8` yang menunjuk ke array lokal di stack -> selalu salin memakai `allocator.dupe(u8, buf)` bila data harus bertahan melampaui scope fungsi.
- **Lupa Uji Leak**: Wajib gunakan `std.testing.allocator` di setiap blok `test { ... }` agar CI gagal otomatis bila ada 1 byte pun yang bocor.

## 5. Standar Output
- Sajikan kode Zig idiomatis (mematuhi versi Zig terbaru) lengkap dengan pola `Allocator` + `defer`/`errdefer`, blok `test` memakai `std.testing.allocator`, dan konfigurasi `build.zig` dengan target optimasi `ReleaseSafe`.
