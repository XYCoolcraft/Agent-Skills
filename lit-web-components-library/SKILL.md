---
name: lit-web-components-library
title: Lit Web Components & Cross-Framework UI Libraries
category: code
weight: 3
summary: Membangun design system library lintas-framework dengan Lit 3: reactive properties, Reactive Controllers, Context, Directives, dan wrapper React/Vue.
triggers: lit element, lit-html, lit web components, ReactiveController, lit context, lit react wrapper, custom element lit, lit directive
---
# Lit Web Components & Cross-Framework UI Libraries

Bangun pustaka komponen UI berbasis Lit 3 yang sangat ringan (~5 KB gzip), dapat dipakai langsung di HTML murni, React, Vue, Angular, dan Svelte, dengan performa update DOM berbasis tagged template literal.

## 1. Reactive Properties, Update Lifecycle & Rendering
- Bedakan `@property()` (publik, dapat diset via atribut HTML maupun JS property) dan `@state()` (internal, memicu re-render tanpa terekspos sebagai atribut):
```ts
import { LitElement, html, css } from 'lit';
import { customElement, property, state } from 'lit/decorators.js';

@customElement('ds-badge')
export class DsBadge extends LitElement {
  static styles = css`
    :host { display: inline-flex; align-items: center; }
    .pill { padding: 0.2rem 0.6rem; border-radius: 999px; background: var(--ds-badge-bg, #e2e8f0); }
  `;

  @property({ type: String, reflect: true }) variant: 'neutral' | 'success' | 'danger' = 'neutral';
  @state() private dismissed = false;

  protected render() {
    if (this.dismissed) return null;
    return html`<span part="pill" class="pill"><slot></slot></span>`;
  }
}
```
- **Siklus Update Asinkron**: Lit men-batch perubahan properti ke microtask. Gunakan `willUpdate(changed)` untuk menghitung state turunan *sebelum* `render()` (mencegah double render), `firstUpdated()` untuk inisialisasi DOM sekali saja, dan `await el.updateComplete` di unit test.

## 2. Komposisi dengan Reactive Controllers & `lit context`
- Hindari hierarki inheritance dalam (`BaseA -> BaseB -> Comp`). Ekstrak logika stateful yang reusable (ResizeObserver, MediaQuery, FocusTrap, Router) ke **ReactiveController** (`host.addController(this)` dengan hook `hostConnected` / `hostDisconnected`).
- Gunakan `lit context` (`createContext`, `@provide`, `@consume`) untuk menyediakan tema, locale, atau state parent-child (mis. `ds-tabs` -> `ds-tab-panel`) tanpa prop drilling.
- **Directives Bawaan**: pakai `repeat(items, (i) => i.id, (i) => html`...`)` untuk list dinamis agar DOM node di-reuse dengan benar, `classMap`/`styleMap` untuk kelas dinamis, `live()` untuk sinkronisasi nilai input, dan `createRef` + `ref()` untuk referensi DOM.

## 3. Distribusi Library & Wrapper Lintas-Framework
- **Custom Elements Manifest (`@custom-elements-manifest/analyzer`)**: dokumentasikan atribut, slot, event, dan CSS parts dengan JSDoc (`@slot`, `@fires`, `@csspart`, `@cssprop`) untuk auto-generate dokumentasi Storybook dan autocomplete IDE.
- **React Compatibility**: gunakan `lit react wrapper` (`createComponent`) untuk membungkus custom event menjadi callback React (`onSelect`) dengan tipe TypeScript penuh (terutama untuk React 18 ke bawah).
- **SSR dengan `@lit-labs/ssr`**: pastikan komponen tidak mengakses `window`/`document` di `constructor()` atau `render()` agar bisa dirender sebagai Declarative Shadow DOM di server.

## 4. Edge Cases & Failure Modes
- **Jangan Mutasi Objek/Array In-Place**: `this.items.push(x)` tidak memicu update karena referensi tidak berubah; selalu buat referensi baru (`this.items = [...this.items, x]`) atau panggil `this.requestUpdate()`.
- **Reflect Berlebihan**: jangan set `reflect: true` pada properti objek/array atau properti yang berubah tiap frame — serialisasi ke atribut DOM sangat mahal.

## 5. Standar Output
- Sajikan komponen Lit TypeScript dengan JSDoc manifest lengkap, `static styles`, ReactiveController bila ada side effect, dan konfigurasi `package.json` `exports` tree-shakeable.
