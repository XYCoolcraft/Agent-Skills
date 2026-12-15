---
name: sound-design-foley-games-film
title: Sound Design, Foley Recording & Interactive Audio (Wwise/FMOD)
category: media
weight: 3
summary: Perancangan suara film dan game profesional: teknik rekaman foley, layering SFX berdampak, arsitektur audio interaktif Wwise/FMOD, dan manajemen polifoni.
triggers: sound design, foley audio, efek suara game, wwise fmod, sfx film, audio interaktif
---

# Sound Design, Foley Recording & Interactive Audio (Wwise/FMOD)

Audio yang tepat mampu menggandakan bobot pukulan, rasa takut, dan realisme sebuah dunia—sedangkan satu suara langkah kaki yang berulang identik 50 kali langsung menghancurkan imersi pemain. Sound design profesional memadukan **rekaman organik (Foley)**, **sintesis berlapis**, dan **implementasi dinamis** sesuai konteks ruang.

## 1. Tiga Pilar Sound Design & Teknik Layering SFX
Suara tunggal jarang terasa penuh di layar lebar atau game; bangun efek suara ikonik lewat **3 lapis frekuensi**:
1. **Low / Weight (30–150 Hz)**: *sub-boom*, tendangan drum yang di-pitch turun, atau guncangan fisik yang memberi "berat".
2. **Mid / Body & Character (200 Hz–3 kHz)**: identitas objek sebenarnya (kayu patah, logam beradu, deru mesin, geraman).
3. **High / Transient & Air (4–16 kHz)**: kilatan tajam (*attack transient*), serpihan kaca, desisan, atau tekstur permukaan yang membuat suara "menembus" musik.
- **Micro-Offsetting**: geser waktu mulai antar-layer 10–35 ms (*pre-transient whoosh* → *impact* → *debris tail*) agar tidak menumpuk menjadi satu gumpalan *clipping* dan terasa jauh lebih sinematik.

## 2. Produksi Foley & Rekaman Lapangan (Field Recording)
- **Kunci Foley Meyakinkan**: rekaman objek asli sering terdengar lemah di mikrofon—gunakan substitusi kreatif (*seledri dipatahkan* untuk tulang/ranting, *sarung tangan kulit ditepuk* untuk kepakan sayap, *tepung maizena diremas* untuk langkah salju).
- **Standar Rekam**: rekam di **24-bit / 96 kHz** (atau 192 kHz untuk suara yang akan di-*pitch-down* ekstrem hingga 2 oktaf tanpa artefak kusam), gunakan mikrofon *shotgun/small-diaphragm condenser* ber-self-noise rendah di ruang kering (*dead room*), dan beri nama file mengikuti standar **UCS (Universal Category System)** seperti `FOOTStep_Gravel_Run_01.wav`.

## 3. Arsitektur Audio Interaktif Game (Wwise / FMOD)
- **Anti-Machine-Gun Effect**: untuk suara berulang (langkah kaki, tembakan, UI klik), siapkan minimal **5–8 variasi rekaman** di dalam *Random Container* dengan *shuffle no-repeat*, ditambah modulasi acak tipis pada **Pitch (±50–100 cents)** dan **Volume (±1,5 dB)**.
- **RTPC (Real-Time Parameter Control)**: ikat parameter gameplay (kecepatan mobil, sisa HP, ketinggian jatuh, jenis material lantai `Wood/Metal/Water`) langsung ke *filter cutoff*, pitch, dan *layer crossfade* secara real-time.
- **Spatialization, Occlusion & Voice Limiting**: atur kurva *distance attenuation* (roll-off volume + LPF semakin jauh agar frekuensi tinggi hilang alami), terapkan *obstruction/occlusion* saat sumber di balik tembok, dan batasi jumlah suara aktif (*voice limit / priority stealing*) agar CPU tidak meledak di pertempuran ramai.

## 4. Standar Output
- Sajikan **Audio Asset List & UCS Naming Table**, **Resep Layering SFX** untuk aset hero, **Arsitektur Event & Parameter Wwise/FMOD**, serta panduan integrasi *mix bus* (Dialogue, SFX, Foley, Ambience, Music) dan *ducking/sidechain* prioritas.
