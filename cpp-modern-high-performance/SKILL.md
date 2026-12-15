---
name: cpp-modern-high-performance
title: Modern C++20/23 Systems & High-Performance Engineering
category: code
weight: 3
summary: Pengembangan C++20/23 modern yang aman memori dan super cepat: RAII, smart pointers, span/string_view, cache locality, CMake, dan sanitizers.
triggers: c++20, c++23, modern c++, raii, cmake, valgrind, addresssanitizer, cpp performance, smart pointer
---

# Modern C++20/23 Systems & High-Performance Engineering

C++ modern bukan "C with classes". Tulis kode bebas `new`/`delete` manual, bebas Undefined Behavior (UB), dan sadar arsitektur cache CPU sejak baris pertama.

## 1. Keamanan Memori & Kepemilikan (RAII Mutlak)
- **Zero Raw Owning Pointers**: Gunakan objek stack/nilai (*value semantics*) sebagai default; gunakan `std::unique_ptr` untuk kepemilikan tunggal, dan `std::shared_ptr` hanya jika kepemilikan bersama benar-benar diperlukan. Raw pointer / reference hanya untuk observasi non-owning.
- **Rule of Zero**: Desain class agar tidak perlu menulis destructor, copy/move constructor manual dengan mendelegasikan manajemen resource ke `std::vector`, `std::string`, `std::unique_ptr`, atau RAII wrapper kecil.
- **Zero-Copy Views**: Terima parameter baca-saja dengan `std::string_view` dan `std::span<const T>` (bukan `const std::string&` yang memicu alokasi saat menerima string literal)—waspadai lifetime agar view tidak hidup lebih lama dari sumbernya (*dangling view*).

## 2. Performa Nyata & Cache Locality
- **Data-Oriented Design**: `std::vector` contiguous hampir selalu mengalahkan `std::list` atau `std::map` (pointer chasing merusak L1/L2 CPU cache). Gunakan `.reserve(n)` bila ukuran diketahui, dan pertimbangkan **Structure of Arrays (SoA)** untuk hot loop numerik/game/SIMD.
- Hindari alokasi heap di dalam hot loop; gunakan `std::pmr` / arena allocator / object pool untuk sistem real-time atau low-latency.

## 3. Build Hygiene & Sanitizers Wajib
- Kompilasi dengan warning ketat (`-Wall -Wextra -Wpedantic -Wshadow -Wconversion`) dan uji seluruh suite test di CI dengan **ASan + UBSan** (`-fsanitize=address,undefined -fno-omit-frame-pointer`) serta **TSan** (`-fsanitize=thread`) untuk kode multithreaded.
- Gunakan Modern Target-Based **CMake** (`target_include_directories`, `target_link_libraries` dengan `PRIVATE/PUBLIC/INTERFACE`—bukan `include_directories` global).

## 4. Standar Output
- Berikan kode C++20/23 idiomatis, `CMakeLists.txt` modern, serta perintah build + uji dengan AddressSanitizer/UBSan.
