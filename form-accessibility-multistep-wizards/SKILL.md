---
name: form-accessibility-multistep-wizards
title: Form Accessibility, ARIA Live Regions & Multi-Step Wizards
category: code
weight: 3
summary: Arsitektur form multi-langkah aksesibel standar WCAG 2.2 AA: focus management antar-step, error summary live region, autocomplete tokens, dan persistensi draft.
triggers: form accessibility, multi-step wizard, aria-live form, aria-describedby, error summary a11y, step indicator aria, wcag form, autocomplete attribute
---
# Form Accessibility, ARIA Live Regions & Multi-Step Wizards

Bangun form panjang dan *multi-step wizard* (registrasi KYC, checkout, pengajuan kredit, survei kompleks) yang mudah diselesaikan oleh semua pengguna — termasuk pengguna keyboard murni, pembaca layar (NVDA/VoiceOver), dan pengguna mobile — tanpa kehilangan data di tengah jalan.

## 1. Anatomi Field Form Aksesibel (WCAG 2.2 AA)
- **Wajib `<label for="...">` Eksplisit**: JANGAN pernah menjadikan `placeholder` sebagai pengganti label (hilang saat diketik dan kontrasnya rendah).
- **Tautkan Deskripsi & Error via `aria-describedby`**:
```html
<label for="nik">Nomor Induk Kependudukan (NIK)</label>
<p id="nik-hint" class="hint">16 digit angka sesuai KTP.</p>
<input id="nik" name="nik" type="text" inputmode="numeric" autocomplete="off"
       aria-describedby="nik-hint nik-error" aria-invalid="true" required />
<p id="nik-error" class="error" role="alert">NIK harus terdiri dari tepat 16 digit angka.</p>
```
- **Grup Radio/Checkbox**: wajib bungkus dalam `<fieldset>` dengan `<legend>` agar pembaca layar membacakan pertanyaan grup sebelum tiap opsi.
- **Autofill & Mobile Keyboard**: pasang `autocomplete` standar (`given-name`, `email`, `tel`, `postal-code`, `one-time-code`) dan `inputmode` (`numeric`, `decimal`, `email`, `tel`) — bukan `type="number"` untuk NIK/nomor kartu/kode pos (karena `type="number"` menghapus nol di depan dan punya spinner yang tidak diinginkan).

## 2. Navigasi, Focus Management & Validasi Multi-Step Wizard
- **Indikator Langkah Semantik**: gunakan `<nav aria-label="Progres pendaftaran"><ol>...</ol></nav>` dengan `aria-current="step"` pada langkah aktif dan status terucap (`Langkah 2 dari 4: Alamat Pengiriman`).
- **Focus Management Saat Pindah Langkah**: saat pengguna menekan *"Lanjut"* atau *"Kembali"*, pindahkan fokus secara terprogram ke heading langkah baru (`<h2 ref={stepHeadingRef} tabIndex={-1}>`) dan perbarui `document.title` (mis. `"Langkah 2/4: Pengiriman — Checkout"`) agar pengguna pembaca layar langsung tahu konteks berpindah.
- **Error Summary Banner pada Submit Gagal**: jika ada >= 1 error saat submit langkah, tampilkan kotak ringkasan error di atas form dengan `tabIndex={-1}` + `role="alert"`, pindahkan fokus ke kotak tersebut, dan sediakan tautan `<a href="#field-id">` yang langsung memfokuskan input bermasalah.
- **Validasi Per Langkah (Scoped Schema)**: pecah skema Zod per step (`step1Schema`, `step2Schema`) lalu gabungkan di langkah tinjauan (*Review & Confirm*) sebelum submit final ke server.

## 3. Persistensi Draft, Review Step & Anti-Kehilangan Data
- **Persistensi Draft Otomatis**: simpan progres non-sensitif ke `sessionStorage` / IndexedDB (JANGAN simpan CVV kartu kredit, password, atau foto KTP mentah di `localStorage`!). Sinkronkan nomor langkah dengan URL query (`?step=2`) agar tombol Back browser berjalan alami tanpa membuang seluruh wizard.
- **Halaman Review dengan Tombol "Ubah" per Bagian**: sesuai praktik terbaik GOV.UK / WCAG, sediakan halaman ringkasan sebelum submit final dengan tombol *"Ubah"* yang membawa pengguna kembali ke langkah spesifik lalu langsung kembali ke ringkasan.

## 4. Standar Output
- Sertakan struktur state machine wizard, skema validasi per langkah, implementasi focus management + Error Summary ARIA, dan aturan input `inputmode`/`autocomplete` yang tepat.
