---
name: webgpu-compute-shaders-wgsl
title: WebGPU Compute Shaders & WGSL Graphics Pipeline
category: code
weight: 3
summary: Pemrograman GPU modern di browser dengan WebGPU & WGSL: compute shaders, storage buffers, workgroup_size, bind groups, readback staging, dan device lost.
triggers: webgpu, wgsl, compute shader, navigator.gpu, createComputePipeline, workgroup_size, storage buffer, gpu adapter
---
# WebGPU Compute Shaders & WGSL Graphics Pipeline

Manfaatkan komputasi paralel GPU langsung di browser untuk simulasi fisika/partikel jutaan elemen, pemrosesan gambar/audio real-time, maupun inferensi ML klien dengan API WebGPU dan bahasa shader WGSL.

## 1. Device Initialization, Limits & Error Scopes
- Selalu periksa ketersediaan `navigator.gpu`, minta adapter dengan `powerPreference: 'high-performance'`, dan tangani `device.lost` (jangan asumsikan GPU hidup selamanya):
```ts
if (!navigator.gpu) throw new Error('WebGPU tidak didukung browser ini');
const adapter = await navigator.gpu.requestAdapter({ powerPreference: 'high-performance' });
if (!adapter) throw new Error('Adapter GPU tidak tersedia');
const device = await adapter.requestDevice({
  requiredLimits: {
    maxStorageBufferBindingSize: Math.min(256 * 1024 * 1024, adapter.limits.maxStorageBufferBindingSize),
  },
});
device.lost.then((info) => console.error('WebGPU device lost:', info.reason, info.message));
```
- Bungkus pembuatan pipeline/shader saat pengembangan dengan `device.pushErrorScope('validation')` dan `await device.popErrorScope()` agar error validasi tidak hilang diam-diam.

## 2. Compute Shader WGSL, Workgroups & Memory Alignment
- **Workgroup Sizing**: pilih kelipatan 32/64 (`@workgroup_size(64)` untuk 1D atau `@workgroup_size(8, 8)` untuk 2D gambar) agar selaras dengan warp/wavefront GPU modern. Selalu pasang bounds check `if (gid.x >= params.count) { return; }` saat jumlah elemen bukan kelipatan workgroup!
```wgsl
struct Params { count: u32, dt: f32, _pad0: u32, _pad1: u32 }
@group(0) @binding(0) var<uniform> params: Params;
@group(0) @binding(1) var<storage, read_write> positions: array<vec4<f32>>;

@compute @workgroup_size(64)
fn main(@builtin(global_invocation_id) gid: vec3<u32>) {
  if (gid.x >= params.count) { return; }
  positions[gid.x].y += positions[gid.x].w * params.dt;
}
```
- **Aturan Alignment WGSL (`uniform` vs `storage`)**: `vec3<f32>` memiliki ukuran 12 byte tetapi alignment **16 byte**! Kesalahan alignment struct antara `Float32Array` JS dan `struct` WGSL adalah penyebab #1 output NaN/korup. Lebih aman gunakan `vec4<f32>` atau tambahkan padding eksplisit (kelipatan 16 byte untuk uniform buffer).

## 3. Staging Buffer Readback & Zero-Stall Pipeline
- Buffer `STORAGE` tidak boleh sekaligus memiliki flag `MAP_READ`. Untuk membaca hasil komputasi kembali ke CPU:
  1. Salin dari storage buffer ke staging buffer (`GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ`) via `encoder.copyBufferToBuffer(...)`.
  2. Panggil `device.queue.submit([encoder.finish()])`.
  3. Lakukan `await staging.mapAsync(GPUMapMode.READ)` -> salin `new Float32Array(staging.getMappedRange().slice(0))` -> wajib panggil `staging.unmap()`.
- **Hindari CPU-GPU Stall**: jangan lakukan `mapAsync` di setiap frame animasi 60 FPS; pertahankan data tetap di GPU dan render langsung dari storage buffer yang sama ke vertex/fragment shader.

## 4. Edge Cases & Security
- WebGPU hanya tersedia di **Secure Context** (`https://` atau `localhost`).
- Selalu panggil `buffer.destroy()` dan `texture.destroy()` saat objek tidak dipakai lagi agar VRAM tidak kehabisan memori.

## 5. Standar Output
- Sertakan kode WGSL lengkap dengan alignment aman, kalkulasi `Math.ceil(count / workgroupSize)` untuk `dispatchWorkgroups`, serta fallback deteksi fitur yang jelas.
