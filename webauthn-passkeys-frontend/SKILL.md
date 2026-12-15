---
name: webauthn-passkeys-frontend
title: WebAuthn, Passkeys & FIDO2 Frontend Integration
category: code
weight: 3
summary: Integrasi autentikasi passwordless WebAuthn/Passkeys di frontend: navigator.credentials, Conditional UI autofill, Base64URL encoding, dan error handling.
triggers: webauthn, passkeys, passkey login, navigator.credentials, PublicKeyCredential, conditional mediation, fido2 frontend, simplewebauthn
---
# WebAuthn, Passkeys & FIDO2 Frontend Integration

Implementasikan login *phishing-resistant* dengan Passkeys (Touch ID, Face ID, Windows Hello, YubiKey) di browser secara mulus, menggunakan standar WebAuthn Level 3 dan Conditional UI autofill.

## 1. Alur Registrasi & Autentikasi (Challenge-Response)
- Jangan pernah meng-hardcode challenge di klien. Challenge acak kriptografis (>= 16 byte) **wajib** dibuat oleh server, berumur singkat (2–5 menit), dan bersifat sekali pakai (*single-use*).
- Gunakan helper modern `PublicKeyCredential.parseCreationOptionsFromJSON()` / `parseRequestOptionsFromJSON()` (atau `@simplewebauthn/browser` untuk kompatibilitas lintas browser penuh) agar tidak salah mengonversi `ArrayBuffer` <-> `base64url`:
```ts
import { startRegistration, startAuthentication } from '@simplewebauthn/browser';

async function registerPasskey() {
  const optionsRes = await fetch('/api/auth/passkey/register-options', { method: 'POST' });
  const optionsJSON = await optionsRes.json();
  const attResp = await startRegistration({ optionsJSON });
  const verifyRes = await fetch('/api/auth/passkey/register-verify', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(attResp),
  });
  if (!verifyRes.ok) throw new Error('Verifikasi passkey gagal');
}
```

## 2. Passkey Autofill (Conditional UI) Tanpa Gangguan
- Aktifkan Conditional UI agar passkey muncul otomatis di dropdown autofill kolom username tanpa popup modal yang mengganggu:
  1. Tambahkan `autocomplete="username webauthn"` pada `<input name="username">`.
  2. Cek `await PublicKeyCredential.isConditionalMediationAvailable()`.
  3. Panggil `navigator.credentials.get({ mediation: 'conditional', publicKey, signal: abortController.signal })` saat halaman login dimuat.
  4. **Penting**: batalkan `abortController.abort()` sebelum memicu modal passkey eksplisit (tombol *"Masuk dengan Passkey"*) karena browser hanya mengizinkan satu request WebAuthn aktif dalam satu waktu (`OperationError` bila bentrok).

## 3. Pengaturan Kritis `rpId`, `userVerification` & `authenticatorAttachment`
- **`rpId` (Relying Party ID)**: harus cocok dengan registrable domain (mis. `example.com` untuk `app.example.com` dan `auth.example.com`) dan wajib berjalan di **HTTPS** (kecuali `localhost`).
- **Resident Key / Discoverable Credential**: set `authenticatorSelection: { residentKey: 'required', userVerification: 'preferred' }` agar passkey mendukung login satu klik tanpa mengetik email.
- **Jangan Kunci `authenticatorAttachment: 'platform'` secara Paksa** kecuali kebijakan enterprise mewajibkan — membiarkannya `undefined` memungkinkan pengguna memakai passkey lintas-perangkat via QR Code (Hybrid Transport / caBLE) maupun security key USB.

## 4. Penanganan Error & Recovery UX
- Petakan `DOMException` ke pesan ramah pengguna:
  - `NotAllowedError`: pengguna membatalkan prompt atau timeout (jangan tampilkan error merah menakutkan; cukup reset state tombol).
  - `InvalidStateError` saat registrasi: perangkat/authenticator ini sudah terdaftar untuk akun tersebut (`excludeCredentials` cocok).
  - `SecurityError`: ketidaksesuaian `rpId` atau origin non-HTTPS.
- **Account Recovery**: selalu sediakan metode cadangan (email magic link / recovery codes / mendaftarkan minimal 2 passkey) serta halaman manajemen perangkat yang menampilkan nama authenticator (AAGUID), tanggal dibuat, dan terakhir dipakai.

## 5. Standar Output
- Sertakan alur klien lengkap (registrasi, login eksplisit, Conditional UI + AbortController), struktur JSON kontrak dengan backend, dan tabel penanganan error `DOMException`.
