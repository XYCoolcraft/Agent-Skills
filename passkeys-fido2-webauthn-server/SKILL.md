---
name: passkeys-fido2-webauthn-server
title: Passkeys & FIDO2/WebAuthn Server Implementation
category: security
weight: 4
summary: Implementasi autentikasi passwordless tahan phishing dengan Passkeys/WebAuthn: registration/authentication ceremony, challenge TTL, RP ID, signCount, dan backup/recovery.
triggers: passkey, passkeys, webauthn, fido2, simplewebauthn, passwordless, authenticator, discoverable credential
---

# Passkeys & FIDO2/WebAuthn Server Implementation

**Passkeys (WebAuthn / FIDO2)** menggunakan kriptografi kunci publik yang terikat langsung ke origin domain (**RP ID**) oleh browser/OS — menjadikannya secara matematis **kebal terhadap phishing, credential stuffing, dan kebocoran database password**.

## 1. Dua Ceremony Utama (Registration & Authentication)
Jangan pernah menulis verifikasi CBOR/COSE/ASN.1 dari nol! Gunakan library resmi teraudit: **`@simplewebauthn/server`** (Node/TS), **`go-webauthn/webauthn`** (Go), atau **`py_webauthn`** (Python).

- **1) Registration (`navigator.credentials.create`)**:
  - Server membuat `challenge` kriptografis acak (>= 32 byte) dan menyimpannya di Redis/session dengan **TTL 2–5 menit** (single-use!).
  - Set `rp.id` ke domain registrable (mis. `example.com` agar passkey berfungsi di `app.example.com` dan `m.example.com`), `authenticatorSelection: { residentKey: "required", userVerification: "preferred" }` untuk Passkey modern (*discoverable credential*).
  - Verifikasi di server: cocokkan `challenge` (lalu hapus segera!), `origin` eksak (`https://app.example.com`), `rpIdHash`, flag `UP` (User Present) & `UV` (User Verified jika transaksi sensitif), lalu simpan `credentialID`, `publicKey` (COSE), `counter`, `transports`, dan `backupState` (`BE`/`BS`).

- **2) Authentication (`navigator.credentials.get`)**:
  - Mendukung **Conditional UI (`mediation: "conditional"`)** agar passkey muncul otomatis di dropdown autofill input email (`autocomplete="username webauthn"`).
  - Verifikasi signature menggunakan `publicKey` tersimpan, cocokkan `challenge` (single-use), `origin`, dan `rpIdHash`.

```typescript
// Verifikasi login WebAuthn dengan @simplewebauthn/server
const verification = await verifyAuthenticationResponse({
  response: clientPayload,
  expectedChallenge: storedChallenge, // WAJIB dihapus dari Redis setelah dibaca!
  expectedOrigin: "https://app.example.com",
  expectedRPID: "example.com",
  credential: {
    id: cred.credentialId,
    publicKey: cred.publicKeyBytes,
    counter: cred.counter,
    transports: cred.transports,
  },
  requireUserVerification: true,
});
if (!verification.verified) throw new Error("Passkey verification failed");
await db.updatePasskeyCounter(cred.id, verification.authenticationInfo.newCounter);
```

## 2. Pemahaman Kritis: Synced Passkeys & `signCount`
- Pada hardware security key (YubiKey), `signCount` bertambah tiap login; jika `newCounter <= storedCounter` (saat keduanya > 0), indikasikan kemungkinan **cloned authenticator** dan blokir/alert!
- **Catatan Penting Synced Passkeys** (iCloud Keychain, Google Password Manager, 1Password): Banyak passkey tersinkronisasi cloud mengirim `signCount = 0` terus-menerus! Cek flag `credentialBackedUp` (`BS`) dan jangan memblokir login hanya karena `counter === 0`.

## 3. UX Produksi, Multi-Device & Account Recovery
- Izinkan pengguna mendaftarkan **beberapa passkey** dengan label perangkat (mis. "MacBook Pro", "Pixel 9", "YubiKey 5") dan tampilkan tanggal terakhir dipakai.
- **Jangan Kunci Pengguna di Recovery Loop**: Sediakan jalur pemulihan aman jika pengguna kehilangan semua perangkat (mis. recovery codes satu-kali pakai yang di-hash Argon2id, atau re-verifikasi identitas terverifikasi) tanpa melemahkan akun dengan fallback SMS OTP yang rentan SIM-swap pada akun berisiko tinggi.

## 4. Failure Modes & Mitigasi
- **Challenge Replay**: Lupa menghapus challenge dari Redis setelah verifikasi pertama -> attacker bisa memutar ulang respons otentikasi. Gunakan `GETDEL` atomik di Redis!
- **Origin Mismatch di Mobile App**: Untuk iOS (`apple-app-site-association` `webcredentials`) dan Android (`assetlinks.json` dengan SHA-256 fingerprint APK), `expectedOrigin` mencakup `android:apk-key-hash:...`.

## 5. Standar Output
- Sajikan skema tabel `user_passkeys`, endpoint API Registration & Authentication (options + verify) memakai library standar, pengaturan `assetlinks.json`/`AASA` bila lintas mobile, dan desain alur recovery.
