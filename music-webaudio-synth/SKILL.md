---
name: music-webaudio-synth
title: Musik & suara dengan Web Audio / sintesis
category: media
weight: 2
summary: Osilator, envelope, filter, sequencer, drum sintetis, efek, analyser, ekspor WAV.
triggers: web audio, audio sintetis, synthesizer, synth, sequencer, drum machine, beat maker, musik generatif, generative music, bikin musik, buat musik, efek suara, sound effect, sfx, nada, piano virtual, metronom, wav export
---
# Sintesis Musik, Sequencer & Efek Suara dengan Web Audio API

Bangun instrumen, drum machine, musik generatif, dan efek suara (SFX) jernih langsung di browser menggunakan Web Audio API tanpa file MP3 eksternal—bebas *click/pop* dan mendukung ekspor WAV.

## 1. Fondasi Audio Bersih (Anti-Click & Anti-Clipping)
- **Unlock AudioContext**: selalu buat atau `await ctx.resume()` di dalam handler gestur pengguna (`click`/`pointerdown`).
- **Master Bus aman**: arahkan seluruh suara ke `masterGain → DynamicsCompressorNode → ctx.destination` agar polifoni banyak nada tidak pecah (*clipping*).
- **ADSR Envelope wajib**: jangan pernah memutus osilator tiba-tiba (menimbulkan bunyi *klik* tajam). Gunakan `setValueAtTime` + `linearRampToValueAtTime` / `exponentialRampToValueAtTime` (nilai target eksponensial minimal `0.0001`, bukan `0`), lalu `osc.stop(t + release + 0.02)`.

## 2. Resep Sintesis Instrumen & Drum Realistis
- **Kick**: `OscillatorNode('sine')` dengan pitch drop cepat (`150Hz → 42Hz` dalam 0.09s) + gain decay 0.25s + sedikit waveshaper lembut.
- **Snare**: buffer white noise lewat `BiquadFilterNode('highpass', 1200Hz)` + body triangle `190Hz → 110Hz` berdurasi 0.14s.
- **Hi-Hat**: noise lewat bandpass/highpass `7500Hz`, decay 0.04s (closed) / 0.22s (open).
- **Bass / Lead / Pad**: 2 osilator slightly detuned (`±6 cents`) melewati lowpass filter dengan filter envelope (`frequency` terbuka saat attack lalu menutup lembut) + delay/reverb konvolusi sintetis.

## 3. Timing Presisi & Ekspor WAV
- **Lookahead Scheduler (pola Chris Wilson)**: JANGAN jadwalkan beat langsung di `setInterval` (jitter tinggi). Gunakan timer 25ms untuk mengisi jadwal Web Audio `100ms` ke depan memakai `ctx.currentTime`.
- **Visualisasi**: sambungkan `AnalyserNode` (`fftSize = 2048`) ke Canvas untuk waveform atau spektrum frekuensi real-time.
- **Ekspor WAV**: render komposisi menggunakan `OfflineAudioContext`, lalu encode PCM 16-bit mono/stereo dengan header RIFF/WAVE 44-byte untuk diunduh sebagai `.wav`.
