---
name: framer-motion-gsap-advanced
title: Framer Motion & GSAP Advanced Orchestration
category: code
weight: 3
summary: Orkestrasi animasi web tingkat produksi dengan Motion (Framer Motion) dan GSAP: FLIP layoutId, ScrollTrigger, timeline choreography, spring physics, dan cleanup.
triggers: framer motion, gsap scrolltrigger, motion react, layoutId, AnimatePresence, gsap timeline, Flip plugin, useGSAP
---
# Framer Motion & GSAP Advanced Orchestration

Rancang koreografi animasi antarmuka yang terasa fisik, responsif terhadap interupsi pengguna, berjalan konsisten 60–120 FPS, dan bersih dari memory leak maupun distorsi layout.

## 1. Kapan Memakai Motion (Framer Motion) vs GSAP
- **Motion (`motion react`)**: paling kuat untuk animasi *state-driven* di React — shared element transitions (`layoutId`), mount/unmount (`AnimatePresence`), gesture drag/swipe dengan inersia pegas (`useMotionValue`, `useSpring`, `useTransform`), dan micro-interactions UI.
- **GSAP (`gsap` + `ScrollTrigger` + `Flip` + `Observer`)**: paling unggul untuk *timeline choreography* multi-tahap yang presisi, *scrollytelling* dengan `pin: true` & `scrub`, animasi SVG kompleks (`MorphSVG`/`DrawSVG`), serta animasi objek non-DOM (kamera Three.js, koordinat Canvas).

## 2. Teknik Lanjut Motion (`motion react`)
- **Zero React Re-Render dengan `MotionValue`**: jangan simpan koordinat pointer atau scroll di `useState`. Gunakan `useMotionValue` + `useTransform` + `useSpring` agar pembaruan langsung ditulis ke DOM tanpa menyentuh React reconciliation.
- **FLIP Layout Animations Tanpa Distorsi**:
  - Bungkus grup tab/kartu dalam `<LayoutGroup id="...">` agar `layoutId` tidak bentrok antar instance komponen.
  - Tambahkan `layout="position"` pada teks/ikon di dalam kontainer yang berubah ukuran agar teks tidak ikut ter-stretch secara aneh saat animasi scale.
  - Gunakan `LazyMotion` dengan `domAnimation` (15 KB) atau `domMax` (25 KB) dan komponen `<m.div>` untuk memangkas ukuran bundle awal.

## 3. Teknik Lanjut GSAP di React/SPA (`useGSAP` & `gsap.matchMedia`)
- **Wajib `useGSAP()` / `gsap.context()`**: di React 18/19 StrictMode, efek dijalankan dua kali. Tanpa `useGSAP` (dari `@gsap/react`), `ScrollTrigger` dan tween akan terduplikasi dan bocor saat navigasi:
```tsx
import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import { useGSAP } from '@gsap/react';

gsap.registerPlugin(ScrollTrigger, useGSAP);

export function HeroSequence() {
  const container = useRef<HTMLDivElement>(null);
  useGSAP(() => {
    const mm = gsap.matchMedia();
    mm.add('(prefers-reduced-motion: no-preference)', () => {
      const tl = gsap.timeline({
        scrollTrigger: { trigger: '.stage', start: 'top top', end: '+=1500', pin: true, scrub: 0.6 }
      });
      tl.from('.headline', { y: 40, opacity: 0, duration: 0.6 })
        .to('.card', { scale: 1.05, stagger: 0.1 }, '<0.2');
    });
  }, { scope: container });
  return <div ref={container}>...</div>;
}
```
- **Refresh Setelah Async Layout**: panggil `ScrollTrigger.refresh()` setelah gambar lazy/font selesai dimuat atau tinggi kontainer berubah agar titik trigger tidak meleset.

## 4. Edge Cases & Aksesibilitas
- **Interupsi Gesture**: selalu pilih spring physics (`type: 'spring', stiffness: 400, damping: 32`) ketimbang easing durasi tetap untuk elemen yang bisa diklik/drag cepat agar kecepatan (*velocity*) tetap terjaga saat diinterupsi.
- **Reduced Motion**: bungkus root aplikasi Motion dengan `<MotionConfig reducedMotion="user">` dan selalu gunakan `gsap.matchMedia()` pada GSAP.

## 5. Standar Output
- Jelaskan arsitektur timeline/physics, sertakan cleanup aman (`useGSAP` atau `AnimatePresence`), konfigurasi `reducedMotion`, dan pastikan properti animasi hanya compositor-safe.
