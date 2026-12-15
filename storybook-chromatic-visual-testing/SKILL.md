---
name: storybook-chromatic-visual-testing
title: Storybook, Interaction Testing & Chromatic Visual Regression
category: code
weight: 3
summary: Setup Storybook 8+ produksi: CSF3 stories, play() interaction tests, addon a11y, MSW mocking, dan Chromatic visual regression di CI.
triggers: storybook, chromatic, csf3, storybook play function, visual regression testing, storybook a11y, storybook msw, autodocs
---
# Storybook, Interaction Testing & Chromatic Visual Regression

Jadikan Storybook bukan sekadar katalog komponen statis, melainkan *living specification* dan gerbang kualitas otomatis untuk interaksi, aksesibilitas, dan regresi visual di CI/CD.

## 1. Component Story Format 3 (CSF3) & Strict Typing
- Gunakan `Meta<typeof Component>` dan `StoryObj<typeof meta>` dengan `satisfies` agar `args` tervalidasi ketat oleh TypeScript.
- Selalu buat cerita untuk **semua state kritis**, bukan hanya happy path: `Default`, `Loading`, `Empty`, `Error`, `LongTextOverflow`, `Disabled`, `MobileViewport`, dan `DarkMode`.
```tsx
import type { Meta, StoryObj } from '@storybook/react';
import { within, userEvent, expect } from '@storybook/test';
import { CheckoutButton } from './CheckoutButton';

const meta = {
  title: 'Commerce/CheckoutButton',
  component: CheckoutButton,
  tags: ['autodocs'],
  args: { totalRp: 245000, disabled: false },
} satisfies Meta<typeof CheckoutButton>;

export default meta;
type Story = StoryObj<typeof meta>;

export const SubmitFlow: Story = {
  play: async ({ canvasElement, step }) => {
    const canvas = within(canvasElement);
    await step('Klik tombol bayar dan verifikasi state loading', async () => {
      const btn = canvas.getByRole('button', { name: /bayar sekarang/i });
      await userEvent.click(btn);
      await expect(btn).toBeDisabled();
      await expect(canvas.getByRole('status')).toHaveTextContent(/memproses/i);
    });
  },
};
```

## 2. Isolasi Data & Determinisme Snapshot
- **API Mocking dengan `msw-storybook-addon`**: definisikan handler MSW per story (`parameters: { msw: { handlers: [...] } }`) agar komponen terhubung API/TanStack Query selalu merender data deterministik tanpa menyentuh backend sungguhan.
- **Anti-Flaky Visual Snapshots**:
  - Bekukan waktu (`Date.now()` / `Intl.DateTimeFormat`) untuk komponen kalender atau timestamp relatif.
  - Nonaktifkan animasi/spinner tak berujung saat snapshot Chromatic (atau tambahkan `data-chromatic="ignore"` pada elemen non-deterministik seperti video/iframe eksternal).
  - Preload web fonts di `.storybook/preview-head.html` dan tunggu `document.fonts.ready` agar tidak terjadi false positive font fallback.

## 3. Chromatic Visual Regression & A11y Gate di CI
- **Multi-Mode Testing**: gunakan `parameters.chromatic.modes` untuk mengambil snapshot serentak di kombinasi viewport (`mobile: 375px`, `desktop: 1280px`) dan tema (`light`, `dark`) tanpa menduplikasi story.
- **TurboSnap (`--only-changed`)**: aktifkan TurboSnap di GitHub Actions agar Chromatic hanya mengambil snapshot story yang terdampak dependency graph Git diff — menghemat 70–85% kuota snapshot dan waktu CI.
- **Test Runner + Axe A11y**: jalankan `@storybook/test-runner` (atau `@storybook/experimental-addon-test` berbasis Vitest Browser Mode) yang otomatis mengeksekusi seluruh `play()` function plus audit `axe-playwright` agar pelanggaran WCAG langsung menggagalkan PR.

## 4. Standar Output
- Sajikan struktur file `.stories.tsx` CSF3 lengkap dengan `play()` test, handler MSW, konfigurasi `modes` Chromatic, dan snippet workflow CI yang menggunakan TurboSnap.
