---
name: mediarecorder-webcodecs-browser-media
title: MediaRecorder, WebCodecs API & Browser Video Pipeline
category: code
weight: 3
summary: Perekaman, pemrosesan, dan transcoding audio/video native di browser: MediaRecorder chunking, WebCodecs VideoEncoder/Decoder, Canvas stream, dan cleanup tracks.
triggers: mediarecorder, webcodecs, VideoEncoder, VideoDecoder, MediaStream, captureStream, browser video recording, mp4-muxer
---
# MediaRecorder, WebCodecs API & Browser Video Pipeline

Bangun perekam layar/kamera yang tahan crash, editor video ringan di browser, dan pipeline kompresi media sisi klien menggunakan **MediaRecorder API** dan **WebCodecs API** berakselerasi hardware GPU.

## 1. MediaRecorder Produksi (Codec Negotiation & Resilient Chunking)
- **JANGAN Hardcode `video/webm;codecs=vp9`**: Safari iOS/macOS umumnya mendukung `video/mp4;codecs=avc1` dan menolak WebM VP9! Selalu negosiasi berurutan lewat `MediaRecorder.isTypeSupported(...)`:
```ts
const CANDIDATES = [
  'video/mp4;codecs=avc1.42E01E,mp4a.40.2',
  'video/webm;codecs=vp9,opus',
  'video/webm;codecs=vp8,opus',
  'video/webm',
];
const mimeType = CANDIDATES.find((t) => MediaRecorder.isTypeSupported(t)) ?? '';
const recorder = new MediaRecorder(stream, {
  mimeType: mimeType || undefined,
  videoBitsPerSecond: 2_500_000,
});
```
- **Timeslice & Streaming Upload**: panggil `recorder.start(5000)` agar `ondataavailable` memancarkan potongan *chunk* setiap 5 detik. Simpan tiap chunk ke IndexedDB (OPFS) atau unggah multipart ke server secara bertahap — sehingga jika tab crash pada menit ke-30, rekaman tidak hilang dan RAM browser tidak meledak menampung satu `Blob` 1 GB.
- **Metadata Durasi WebM**: file WebM hasil MediaRecorder sering tidak memiliki header durasi *seekable* (sehingga video tidak bisa di-scrub). Perbaiki durasi via remux ringan (atau rekam ke MP4/WebCodecs).

## 2. WebCodecs API untuk Kontrol Frame-Level & Editing
- Gunakan **WebCodecs** (`VideoDecoder`, `VideoEncoder`, `AudioEncoder`, `VideoFrame`) di dalam **Web Worker** untuk memotong, memberi watermark Canvas, mengubah resolusi, atau mengekspor animasi Canvas ke MP4 H.264/HEVC pada kecepatan jauh di atas FFmpeg.wasm:
  - **Aturan Emas Memori**: setiap objek `VideoFrame` dan `AudioData` memegang buffer VRAM/GPU! **WAJIB panggil `frame.close()` segera** di blok `finally` setelah selesai digambar atau di-encode — lupa menutup 1 frame per tick akan membuat tab crash OOM dalam hitungan detik!
  - **Backpressure Control**: pantau `encoder.encodeQueueSize`; bila antrean > 5–10 frame, tunggu event `dequeue` atau tunda pembacaan frame berikutnya agar memori antrean tidak meluap.
  - **Muxing Output**: WebCodecs hanya menghasilkan *elementary bitstreams* (`EncodedVideoChunk`). Gabungkan menjadi file MP4/WebM siap putar menggunakan muxer ringan di JS (`mp4-muxer` / `webm-muxer`) atau `FileSystemWritableFileStream` (OPFS) untuk file besar.

## 3. Cleanup Hardware & Edge Cases
- **Matikan Lampu Kamera/Mikrofon**: memanggil `recorder.stop()` **TIDAK** mematikan kamera! Wajib iterasi `stream.getTracks().forEach((track) => track.stop())` saat selesai atau saat komponen unmount.
- **Screen Share Berakhir dari OS**: saat merekam layar (`getDisplayMedia`), dengarkan `videoTrack.addEventListener('ended', ...)` karena pengguna sering mengklik tombol *"Stop sharing"* milik browser, bukan tombol di UI Anda.

## 4. Standar Output
- Sertakan negosiasi `isTypeSupported` lintas Chrome/Safari, strategi timeslice/OPFS anti-OOM, blok `try/finally { frame.close() }` untuk WebCodecs, dan cleanup semua `MediaStreamTrack`.
