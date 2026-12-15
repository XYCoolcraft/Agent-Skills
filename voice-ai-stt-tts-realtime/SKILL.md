---
name: voice-ai-stt-tts-realtime
title: Real-Time Voice AI Pipelines (STT, LLM, TTS & Barge-In)
category: ai
weight: 4
summary: Membangun agen suara AI real-time berlatensi sub-detik: WebRTC/LiveKit, VAD, streaming STT/TTS, sentence chunking, dan penanganan barge-in.
triggers: voice ai, realtime voice, livekit, deepgram, elevenlabs, whisper streaming, barge-in, vad silero, agen suara
---

# Real-Time Voice AI Pipelines (STT, LLM, TTS & Barge-In)

Percakapan suara manusia terasa alami hanya jika jeda respons (*voice-to-voice latency*) berada di bawah **600–900 ms**. Pipeline sekuensial naive (`tunggu selesai bicara → transkrip penuh → tunggu seluruh respons LLM → sintesis seluruh audio`) memakan 4–7 detik dan terasa seperti walkie-talkie rusak.

## 1. Arsitektur Streaming End-to-End (Sub-Detik)
Gunakan transport **WebRTC** (LiveKit / Daily / Pipecat) bukan upload HTTP WAV, dengan 4 tahap paralel ter-pipeline:
1. **Audio Capture & VAD + Turn Detection**: Jalankan Echo Cancellation (AEC) + Noise Suppression di klien + **Silero VAD** / semantic end-of-turn detector di server agar tidak memotong saat user baru jeda 300ms untuk bernapas.
2. **Streaming STT (WebSocket)**: Alirkan frame PCM/Opus langsung ke Deepgram / AssemblyAI / Whisper-streaming untuk mendapatkan interim transcript dan final endpointing dalam < 250ms.
3. **LLM Token Streaming + Sentence Chunker**: Prompt LLM khusus suara (kalimat pendek, natural untuk diucapkan, **nol Markdown/bullet/emoji/URL mentah**, eja angka/singkatan secara lisan). Segera kirim fragmen kalimat pertama (begitu bertemu `.`, `?`, `!`, atau koma panjang) ke TTS tanpa menunggu jawaban selesai!
4. **Streaming TTS**: Alirkan chunk audio PCM/Opus dari TTS (Cartesia / ElevenLabs / OpenAI / Kokoro / Edge-TTS) langsung ke track audio WebRTC.

## 2. Barge-In (Interupsi Pengguna)
- Saat VAD mendeteksi pengguna mulai berbicara di tengah audio AI: **segera hentikan playback audio di klien (< 50ms)**, batalkan stream TTS & generasi LLM yang sedang berjalan (`AbortController`), dan catat hanya teks yang benar-benar sempat terdengar oleh user ke riwayat percakapan agar konteks tetap sinkron.

## 3. Standar Output
- Sertakan diagram budget latensi per komponen (VAD + STT + TTFT + TTS TTFB), system prompt khusus suara, serta kode pipeline streaming dengan pembatalan barge-in yang bersih.
