---
name: mixing-mastering-audio-lufs
title: Mixing & Mastering Engineering (Gain Staging, EQ, Compression & LUFS)
category: media
weight: 3
summary: Teknik mixing & mastering audio profesional di DAW: gain staging bersih, subtractive EQ, kompresi musikal, ruang stereo/reverb, dan standar loudness LUFS streaming.
triggers: mixing mastering, audio mixing, lufs spotify, gain staging, eq kompresor, mastering lagu
---

# Mixing & Mastering Engineering (Gain Staging, EQ, Compression & LUFS)

Mix yang jernih, bertenaga, dan terdengar seragam di speaker ponsel maupun klub bukan hasil menumpuk 15 plugin mahal di master bus—ia lahir dari **keseimbangan volume statis, alokasi ruang frekuensi tanpa tabrakan, kontrol dinamika sadar, dan referensi kalibrasi**.

## 1. Persiapan Sesi & Gain Staging Presisi
- **Level Nominal Sehat**: atur *clip gain* tiap track sebelum masuk plugin agar rata-rata berada di sekitar **-18 dBFS RMS (puncak -12 hingga -6 dBFS)**. Ini menjaga *headroom* luas di mix bus (puncak master pra-mastering di **-6 hingga -3 dBFS**) dan membuat plugin emulasi analog bekerja di *sweet spot*.
- **Static Mix Dulu (Volume & Panning)**: sebelum menyentuh EQ/kompresor, seimbangkan seluruh track hanya dengan fader dan panning (*LCR* atau bertingkat: Kick/Bass/Lead Vocal/Snare di Center; gitar ganda/overhead/synth melebar). Cek di **Mono**—jika vokal atau instrumen utama menghilang, ada masalah *phase cancellation*!

## 2. Strategi EQ & Manajemen Spektrum Frekuensi
- **High-Pass Filter (HPF) Disiplin**: bersihkan gemuruh sub tak perlu di track non-bas (vokal HPF 70–100 Hz, gitar akustik/listrik 80–120 Hz, hi-hat/overhead 200–400 Hz) agar ruang **30–120 Hz** lega khusus untuk Kick dan Bass.
- **Subtractive Dulu, Additive Kemudian**: potong resonansi mengganggu dengan Q sempit (*mud* di **200–400 Hz**, suara kotak/*boxy* di **500–800 Hz**, *harshness/nasal* di **2–4 kHz**), lalu angkat karakter dengan Q lebar (*air* vokal di 10–12 kHz).
- **Kick vs Bass Separation**: tentukan siapa raja di sub-low (mis. Kick mendominasi 50–60 Hz, Bass di 80–120 Hz, atau sebaliknya) + gunakan *sidechain compression* / *dynamic EQ* halus 2–3 dB saat Kick memukul.

## 3. Kompresi, Ruang (Reverb/Delay) & Glue
- **Atur Attack & Release Sesuai Tujuan**:
  - *Attack lambat (20–40 ms)*: membiarkan *transient* awal lewat → suara terasa lebih *punchy* (drum, snare, bas petik).
  - *Attack cepat (1–5 ms)*: menjinakkan puncak tajam → suara lebih halus dan mundur (vokal agresif, gitar ritme).
  - *Release*: selaraskan dengan tempo lagu agar jarum *gain reduction* kembali ke 0 tepat sebelum ketukan berikutnya (bernapas, tidak *pumping* rusak).
- **Serial & Parallel Compression**: untuk vokal pop modern, gabungkan 2 kompresor ringan (1176 cepat untuk potong puncak 3–5 dB → LA-2A opto halus untuk meratakan badan 2–3 dB) ketimbang 1 kompresor bekerja ekstrem 12 dB.
- **Reverb & Delay via Aux Send (Bukan Insert)**: selalu pasang **Abbey Road Reverb Trick** (HPF ~400–600 Hz & LPF ~6–8 kHz pada return reverb) agar gema tidak membuat mix berlumpur; gunakan *pre-delay* 20–50 ms agar vokal tetap dekat di depan.

## 4. Mastering & Target Loudness (LUFS / True Peak)
- **Rantai Mastering Minimalis**: Linear/Clean Corrective EQ → Bus Glue Compression (1–2 dB GR, ratio 1.5:1–2:1) → Subtle Saturation/Tape → Stereo Imager (mono-kan bas < 100–120 Hz) → True Peak Limiter.
- **Standar Delivery**:
  - Streaming Musik (Spotify/Apple/YouTube): normalisasi di -14 hingga -16 LUFS, namun master komersial kompetitif biasanya ditargetkan di **-11 hingga -8 LUFS Integrated** (tergantung genre, jaga *crest factor* tidak gepeng) dengan **True Peak <= -1,0 dBTP**.
  - Podcast / Broadcast: **-16 LUFS** (stereo) / **-19 LUFS** (mono) dengan True Peak <= -1,0 dBTP.
  - Ekspor WAV 24-bit / 44.1 atau 48 kHz (tambahkan *dither* hanya saat menurunkan bit depth ke 16-bit).

## 5. Standar Output
- Sajikan **Signal Chain per Bus/Instrumen**, **Peta Alokasi Frekuensi & Panning**, langkah diagnostik masalah mix spesifik (*vokal tenggelam, bas hilang di HP, sibilance tajam*), dan **Mastering QC Checklist**.
