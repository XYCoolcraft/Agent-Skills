---
name: motion-graphics-ae-rive-pipeline
title: Motion Graphics Pipeline (After Effects, Lottie & Rive)
category: design
weight: 3
summary: Pipeline motion graphics modern untuk brand dan produk digital: 12 prinsip animasi, kurva easing, workflow After Effects ke Lottie/Bodymovin, dan state machine Rive.
triggers: motion graphics, after effects, animasi rive, lottie animation, motion design, bodymovin
---

# Motion Graphics Pipeline (After Effects, Lottie & Rive)

Motion graphics profesional bukan sekadar menggerakkan keyframe dari titik A ke B dengan *linear easing*. Gerakan yang terasa "mahal" memiliki **bobot fisik, antisipasi, ritme asimetris, dan integrasi bersih** ke aplikasi web/mobile tanpa membebani CPU atau ukuran bundel.

## 1. Fondasi Gerak & Graph Editor (Easing Craft)
- **Jangan Pernah Pakai Linear untuk Gerak Organik**: gunakan *Speed Graph* atau *Value Graph* (kurva kubik Bézier).
  - *UI Entrance (Decelerate)*: cepat di awal lalu mendarat mulus (`cubic-bezier(0.16, 1, 0.3, 1)`).
  - *UI Exit (Accelerate)*: mulai lembut lalu cepat keluar (`cubic-bezier(0.7, 0, 0.84, 0)`).
  - *Standard Transition*: `cubic-bezier(0.4, 0, 0.2, 1)`.
- **Prinsip Animasi Paling Berdampak di Motion UI/Brand**:
  1. *Anticipation & Overshoot*: sedikit tarik mundur sebelum meluncur, atau lewati target 5–8% lalu memantul halus (*spring physics*).
  2. *Follow-Through & Overlapping Action*: elemen sekunder (ikon, bayangan, teks) tiba 2–4 frame lebih lambat dari kontainer utama (*staggering*) agar tidak terasa kaku seperti balok kayu.
  3. *Arcs*: gerakan diagonal/melompat selalu mengikuti lintasan lengkung, bukan garis lurus patah.
  4. *Match Timing*: mikro-interaksi **150–300 ms**, transisi layar **300–500 ms**, animasi brand/explainer mengikuti ritme **24 fps** (sinematik) atau **30/60 fps** (UI tajam).

## 2. Pipeline After Effects → Lottie (JSON / dotLottie)
Jika animasi masuk ke web/iOS/Android via Lottie, patuhi batasan mesin renderer sejak menit pertama di Illustrator/AE:
- **Wajib Shape Layers**: konversi aset Illustrator (`Create Shapes from Vector Layer`), bersihkan *Merge Paths* rumit, dan hindari *layer styles* berat (Drop Shadow AE, Gaussian Blur, Glow, 3D Camera, Expressions kompleks yang tidak di-bake).
- **Optimasi Ukuran File**: kompres ke `.lottie` (dotLottie ZIP), hapus *hidden layers*, gunakan *trim paths* dan *transform* (Position/Scale/Rotation/Opacity) ketimbang *path morphing* ber-vertex ratusan.
- **Uji Lintas Renderer**: selalu tes hasil ekspor di LottieFiles Preview untuk Canvas, SVG, iOS, dan Android—beberapa *track matte* bekerja di SVG tetapi pecah di Canvas/mobile.

## 3. Pipeline Interaktif dengan Rive (State Machines)
Pilih **Rive** (alih-alih Lottie) ketika animasi perlu merespons input pengguna secara *real-time* (hover, drag, progress bar, karakter maskot interaktif, game UI):
- **Arsitektur State Machine**: definisikan **Inputs** (`Boolean`, `Number`, `Trigger`), **States** (Idle, Hover, Active, Success, Error), dan **Transitions** dengan *blend duration* (mis. 150 ms) agar perpindahan antar-animasi mulus tanpa patah.
- **Bones, Constraints & Listeners**: gunakan *skeletal rigging* untuk deformasi ringan (file `.riv` sering < 50 KB vs video/Lottie megabita) dan *Data Binding* untuk teks dinamis dari kode aplikasi.

## 4. Standar Output
- Sajikan **Motion Spec & Storyboard Timing** (durasi ms, kurva easing, urutan stagger), **Decision Matrix (AE Video vs Lottie vs Rive vs CSS)**, panduan struktur layer bersih, dan **Developer Handoff Spec** (nama input State Machine, trigger, dan fallback `prefers-reduced-motion`).
