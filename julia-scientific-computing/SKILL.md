---
name: julia-scientific-computing
title: Julia High-Performance Scientific Computing & SciML
category: code
weight: 3
summary: Komputasi ilmiah berkecepatan C dengan Julia: type stability, multiple dispatch, zero-allocation hot loops, DifferentialEquations.jl, JuMP, dan GPU computing (CUDA.jl).
triggers: julia language, scientific computing julia, differentialequations.jl, jump optimization, type stability, multiple dispatch, sciml
---

# Julia High-Performance Scientific Computing & SciML

Julia memecahkan *two-language problem* (prototipe di Python/MATLAB, tulis ulang di C++/Fortran) melalui kompilasi LLVM JIT berbasis **Multiple Dispatch**. Namun menulis Julia dengan kebiasaan Python—variabel global non-konstan, *abstract field types*, atau alokasi array di dalam loop—bisa membuat kode Julia **50–100× lebih lambat** dari potensi aslinya!

## 1. Hukum Performa Julia (Zero-Allocation & Type Stability)
1. **Type Stability (Mutlak!)**: tipe kembalian fungsi harus dapat disimpulkan secara deterministik hanya dari *tipe* argumennya. Verifikasi hot function dengan `@code_warntype f(args...)` — cari peringatan warna merah (`Any`, `Union{Int, Float64}`)!
2. **Jangan Pernah Pakai Non-Const Global di Hot Path**: bungkus seluruh komputasi dalam fungsi, atau deklarasikan `const` / lewatkan parameter lewat argumen struct.
3. **Concrete Struct Fields**: JANGAN tulis `struct Params; a::Real; v::Vector; end`. Gunakan **parametric concrete struct**:
   ```julia
   struct Params{T<:AbstractFloat}
       alpha::T
       beta::T
       cache::Vector{T}
   end
   ```
4. **Column-Major Memory Order & Pre-Allocation**: seperti Fortran/MATLAB (berlawanan dengan C/NumPy!), Julia menyimpan matriks secara **column-major** — iterasi indeks baris `i` di loop terdalam (`for j in 1:N, i in 1:M; A[i,j] ...`). Gunakan operator titik broadcast *in-place* (`.=`, `@.`, `mul!`) dan `@views` untuk menghilangkan alokasi sementara di dalam loop!

## 2. Ekosistem Unggulan: SciML, JuMP & Parallelism
- **`DifferentialEquations.jl` (SciML)**: ekosistem solver ODE/SDE/DAE/PDE terkaya di dunia. Gunakan bentuk *in-place* `f!(du, u, p, t)` agar zero-allocation; pilih solver adaptif (`Tsit5()` untuk non-stiff, `Rodas5P()` / `FBDF()` untuk stiff, atau `AutoTsit5(Rosenbrock23())`).
- **`JuMP.jl`**: bahasa pemodelan optimasi aljabar (LP, MILP, NLP, SDP) yang agnostik solver (HiGHS, Ipopt, Gurobi, Clarabel) dengan performa kompilasi instan.
- **Paralelisme**: `Threads.@threads` (CPU shared-memory; hindari *data race* dengan buffer per thread), `StaticArrays.jl` (`SVector`/`SMatrix` di stack tanpa alokasi heap untuk vektor kecil $\le 100$ elemen — sangat cepat untuk fisika/robotika!), dan `CUDA.jl` / `KernelAbstractions.jl` untuk GPU.

## 3. Benchmarking & Manajemen Lingkungan
```julia
using BenchmarkTools
# Selalu interpolasi variabel global dengan $ agar tidak mengukur overhead lookup global!
@btime my_solver!($du, $u, $p, 0.0)
# Target hot loop ilmiah: 0 allocations (0 bytes)!
```
- **Reproducibility**: selalu buat lingkungan per proyek (`Pkg.activate(".")`) dengan `Project.toml` & `Manifest.toml` tersimpan di Git; gunakan `PackageCompiler.jl` untuk membuat *sysimage* jika waktu startup (*Time-To-First-X / TTFX*) menjadi kendala di produksi CLI/API.

## 4. Failure Modes Umum
- **Slicing Array Membuat Salinan**: `A[:, j]` di Julia membuat alokasi baru! Gunakan `@view A[:, j]` atau `@views` di depan fungsi.
- **Over-Specializing pada Tuple/Struct Besar**: terlalu banyak tipe parametrik berbeda dapat memperlama kompilasi; pisahkan konfigurasi I/O dari kernel numerik.

## 5. Standar Output
Berikan kode Julia idiomatik ber-`struct` konkret, bentuk *in-place* zero-allocation (`f!`, `@views`, `@.`), perintah diagnostik `@code_warntype` & `@btime`, serta struktur `Project.toml` untuk ekosistem target (`DifferentialEquations.jl`/`JuMP.jl`/`CUDA.jl`).
