---
name: whisper-speech-recognition-finetuning
title: Speech Recognition (ASR), Whisper Fine-Tuning & Diarization
category: ai
weight: 3
summary: Pipeline ASR produksi & fine-tuning Whisper (LoRA/Full) untuk Bahasa Indonesia/daerah/jargon: normalisasi teks, VAD anti-halusinasi, WhisperX forced alignment, dan evaluasi WER/CER.
triggers: whisper fine tuning, speech recognition, asr indonesia, faster whisper, whisperx, wer cer, speaker diarization, vad silero
---

# Speech Recognition (ASR), Whisper Fine-Tuning & Diarization

Whisper *out-of-the-box* sangat kuat untuk Bahasa Inggris bersih, namun sering mengalami **WER 25–45%** pada audio telepon 8 kHz, aksen daerah Indonesia, *code-switching* (Indonesia–Inggris–Jawa/Sunda), jargon medis/finansial, serta rentan **halusinasi berulang** (*"Terima kasih telah menonton..."*) pada segmen hening panjang.

## 1. Arsitektur Pipeline ASR Produksi (Anti-Halusinasi)
JANGAN pernah memasukkan file audio 1 jam mentah langsung ke Whisper! Bangun 4 tahap:
1. **Audio Standardization**: konversi ke mono 16 kHz PCM (`ffmpeg -ac 1 -ar 16000`), opsional *loudness normalization* (`loudnorm`) — hindari *denoiser* terlalu agresif yang memotong konsonan desis (`s`, `f`, `t`).
2. **Voice Activity Detection (Silero VAD)**: potong audio pada jeda bicara alami menjadi segmen aktif 5–25 detik. Menghilangkan segmen hening/musik memotong halusinasi Whisper hingga >90%!
3. **Batched Inference (`faster-whisper` / CTranslate2 / Insanely Fast Whisper)**: gunakan `whisper-large-v3-turbo` (809M, 6× lebih cepat dari large-v3 dengan akurasi hampir setara) pada `compute_type="float16"` atau `int8_float16`, `beam_size=5`, `condition_on_previous_text=False` (mencegah *repetition loop* menular antar segmen!), dan `initial_prompt` berisi daftar ejaan jargon/nama domain.
4. **Word-Level Alignment & Speaker Diarization (WhisperX + Pyannote 3.1)**: jalankan *Wav2Vec2 forced alignment* untuk timestamp presisi per kata (±50 ms), lalu petakan ke segmen pembicara hasil Pyannote untuk menghasilkan transkrip multi-pembicara akurat.

## 2. Fine-Tuning Whisper untuk Domain & Bahasa Indonesia
- **Persiapan Data**: butuh minimal 10–50 jam audio berlabel akurat (segmen ≤30 detik, karena encoder Whisper fixed 30s *log-Mel spectrogram* 80/128 bin). Lakukan **Data Augmentation** (*SpecAugment*, simulasi codec telepon G.711/MP3 bitrate rendah, *background noise* SNR 5–20 dB) agar tahan kondisi lapangan.
- **LoRA vs Full Fine-Tuning**: untuk data <20 jam, **LoRA** (`r=32`, target `q_proj, v_proj, k_proj, out_proj`) mencegah *catastrophic forgetting* pada kemampuan multilingual/*code-switching*. Untuk data >100 jam, Full FT dengan `lr=1e-5`, warmup 500 step, dan *freeze* encoder pada beberapa epoch awal bila GPU terbatas.
- **Waspadai Normalization saat Training**: simpan tanda baca dan kapitalisasi asli di transkrip training agar Whisper tetap menghasilkan output siap baca; normalisasi teks (lowercase, hapus tanda baca, standarisasi angka) dilakukan **HANYA saat menghitung metrik WER**.

## 3. Evaluasi Ketat: WER, CER & Domain Term Recall
$$	ext{WER} = rac{S + D + I}{N}$$
(Substitusi + Delesi + Insersi dibagi jumlah kata referensi, pakai `jiwer`).
- Laporkan **WER** sekaligus **CER (Character Error Rate)** (penting untuk mendeteksi error spasi/imbuhan Bahasa Indonesia seperti *"di rumah"* vs *"dirumah"*) dan **Entity/Keyword Error Rate (KER)** khusus nama produk, obat, atau istilah bisnis kritis.

## 4. Standar Output
Berikan skrip pipeline produksi (FFmpeg + Silero VAD + `faster-whisper`/WhisperX + diarization), kode fine-tuning Hugging Face `Seq2SeqTrainer` / PEFT LoRA + konversi ke CTranslate2, serta skrip evaluasi `jiwer` (WER/CER/KER) dengan normalisasi yang adil.
