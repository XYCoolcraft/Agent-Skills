---
name: e2e-testing-playwright
title: E2E Testing & Anti-Flake Engineering (Playwright)
category: code
weight: 3
summary: Pengujian End-to-End deterministik dengan Playwright: user-facing locators, auth state reuse, network mocking, trace debugging, dan CI sharding.
triggers: playwright, e2e test, end to end test, flaky test, cypress, browser automation test
---

# E2E Testing & Anti-Flake Engineering (Playwright)

Suite E2E yang lambat dan sering gagal acak (*flaky*) akan diabaikan oleh tim. Fokuskan E2E pada alur bisnis bernilai tinggi (auth, checkout, core workflow) dengan desain 100% deterministik.

## 1. Locator & Waiting Anti-Flake
- **Larang `waitForTimeout(3000)`**: Semua penungguan wajib event-driven memakai auto-waiting assertion Playwright (`await expect(locator).toBeVisible()`, `toHaveText()`, `toHaveURL()`).
- **Prioritas Locator (User-Facing)**:
  1. `getByRole('button', { name: 'Simpan' })` (juga memverifikasi aksesibilitas!)
  2. `getByLabel(...)` / `getByPlaceholder(...)` / `getByText(...)`
  3. `getByTestId('...')` hanya jika tidak ada semantic role yang stabil.
  4. **Hindari** CSS selector rapuh (`.btn-primary > div:nth-child(2)`) atau XPath panjang.

## 2. Isolasi Data & Kecepatan Eksekusi
- **Reuse Auth State**: Login satu kali di `auth.setup.ts`, simpan ke `storageState` JSON, lalu pakai ulang di seluruh test worker agar tidak login berulang kali lewat UI.
- **Isolasi Test**: Setiap test harus membuat data unik sendiri (via API helper/seeder, bukan klik UI dari awal) dan dapat berjalan secara **paralel** (`fullyParallel: true`) tanpa saling berebut akun atau record database yang sama.
- **Mocking Selektif**: Jangan mock backend sendiri pada E2E utama; mock hanya layanan pihak ketiga eksternal yang tidak deterministik (payment sandbox lambat, CAPTCHA, email gateway) via `page.route()`.

## 3. Debugging & Skala CI
- Aktifkan `trace: 'on-first-retry'`, `screenshot: 'only-on-failure'`, dan `video: 'retain-on-failure'` di `playwright.config.ts` agar setiap kegagalan CI langsung dapat diinspeksi di Trace Viewer.
- Untuk suite besar, gunakan `--shard=1/4` di GitHub Actions matrix dan gabungkan laporan dengan `merge-reports`.

## 4. Standar Output
- Berikan konfigurasi `playwright.config.ts` solid, Page Object / fixture yang tipis (tidak over-abstracted), serta contoh test lengkap yang bebas sleep dan aman dijalankan paralel.
