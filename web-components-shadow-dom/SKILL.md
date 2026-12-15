---
name: web-components-shadow-dom
title: Web Components, Custom Elements & Shadow DOM
category: code
weight: 3
summary: Arsitektur native Web Components: Custom Elements v1 lifecycle, Shadow DOM encapsulation, CSS Parts, ElementInternals form-associated, dan SSR DSD.
triggers: web components, custom elements, shadow dom, attachShadow, connectedCallback, ElementInternals, declarative shadow dom, customElements.define
---
# Web Components, Custom Elements & Shadow DOM

Bangun komponen antarmuka *framework-agnostic* berbasis standar W3C yang terenkapsulasi rapi, aman dari kebocoran CSS, dan kompatibel dengan form HTML native maupun SSR.

## 1. Custom Elements v1 Lifecycle & Reaktivitas Atribut
- **Lifecycle Deterministik**:
  - `constructor()`: inisialisasi state internal dan `this.attachShadow({ mode: 'open' })`, JANGAN baca atribut atau manipulasi light DOM children di constructor karena parser HTML mungkin belum selesai.
  - `connectedCallback()`: pasang event listener eksternal, `ResizeObserver`, dan lakukan render awal yang idempoten (karena elemen bisa dipindah antar DOM dan memicu `connectedCallback` berulang kali).
  - `disconnectedCallback()`: bersihkan seluruh listener, timer, dan observer untuk mencegah memory leak.
  - `observedAttributes` + `attributeChangedCallback(name, oldVal, newVal)`: selalu guard `if (oldVal === newVal) return;` dan sinkronkan *attribute* (string) ke *property* (typed JS) dengan pola refleksi terkontrol.

## 2. Shadow DOM, Constructable Stylesheets & Styling API
- **Constructable Stylesheets**: hindari menyisipkan `<style>` berulang di setiap instance komponen. Buat satu `CSSStyleSheet` per modul lalu bagikan via `adoptedStyleSheets`:
```js
const sheet = new CSSStyleSheet();
sheet.replaceSync(`
  :host { display: inline-block; contain: content; }
  :host([disabled]) { opacity: 0.5; pointer-events: none; }
  button { font: inherit; background: var(--btn-bg, #111); color: var(--btn-fg, #fff); }
`);
class AppButton extends HTMLElement {
  constructor() {
    super();
    const root = this.attachShadow({ mode: 'open' });
    root.adoptedStyleSheets = [sheet];
    root.innerHTML = `<button part="control"><slot></slot></button>`;
  }
}
```
- **Kontrak Styling Publik**: ekspos hanya dua permukaan ke konsumen: **CSS Custom Properties** (`--btn-bg`) untuk tema dan `part="..."` (`::part(control)`) untuk kustomisasi struktural. Gunakan `exportparts` saat membungkus shadow host bersarang.

## 3. Form-Associated Custom Elements (`ElementInternals`) & Aksesibilitas
- Deklarasikan `static formAssociated = true;` dan simpan `this.#internals = this.attachInternals();` agar custom input ikut terkirim dalam `FormData`, mendukung `form.reset()`, validasi Constraint API (`setValidity`, `reportValidity`), serta state ARIA (`this.#internals.role`, `this.#internals.ariaChecked`).
- **Focus Delegation**: gunakan `attachShadow({ mode: 'open', delegatesFocus: true })` agar klik pada area host atau pemanggilan `el.focus()` otomatis memfokuskan elemen interaktif pertama di dalam Shadow DOM.
- **Declarative Shadow DOM (SSR)**: keluarkan `<template shadowrootmode="open">` dari server agar zero-FOUC sebelum JS didefinisikan; cek `if (!this.shadowRoot)` di constructor agar tidak gagal saat hydrasi.

## 4. Edge Cases & Failure Modes
- **Event Retargeting**: event custom di dalam Shadow DOM tidak menembus batas shadow kecuali diset `{ bubbles: true, composed: true }`. Selalu dokumentasikan event mana yang `composed` agar tidak bocor tak terduga.
- **Idempotent Registration**: selalu cek `if (!customElements.get('x-tag')) customElements.define('x-tag', XTag)` untuk mencegah `NotSupportedError` saat HMR atau micro-frontend memuat versi ganda.

## 5. Standar Output
- Sertakan definisi kelas ES module lengkap, TypeScript `HTMLElementTagNameMap` augmentation, daftar atribut/property/events/CSS parts, dan uji siklus hidup mount-unmount.
