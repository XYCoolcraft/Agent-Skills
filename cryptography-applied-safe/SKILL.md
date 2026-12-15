---
name: cryptography-applied-safe
title: Applied Cryptography & Secrets Engineering
category: security
weight: 3
summary: Implementasi kriptografi terapan yang aman: AEAD encryption, password hashing Argon2id, digital signatures, JWT/PASETO, dan manajemen kunci.
triggers: kriptografi, cryptography, aes-gcm, argon2, enkripsi, hmac, envelope encryption, key rotation, ed25519
---

# Applied Cryptography & Secrets Engineering

Aturan pertama kriptografi terapan: **Jangan pernah membuat algoritma kriptografi sendiri** dan jangan gunakan primitif usang (MD5, SHA-1, DES, 3DES, RC4, AES-ECB, RSA PKCS#1 v1.5).

## 1. Pilihan Primitif Modern (Default Aman)
- **Password Hashing**: Gunakan **Argon2id** (pilihan utama OWASP) atau `scrypt` / `bcrypt` (cost >= 12) dengan salt acak unik per password. Jangan pernah memakai SHA-256/HMAC untuk password.
- **Enkripsi Simetris (Data at Rest)**: Gunakan **AEAD** (*Authenticated Encryption with Associated Data*) yaitu **AES-256-GCM** atau **XChaCha20-Poly1305**.
  - Wajib hasilkan **nonce/IV acak unik** lewat CSPRNG (`crypto.randomBytes`, `os.urandom`) untuk setiap enkripsi. Reuse nonce pada AES-GCM menghancurkan kerahasiaan dan autentikasi sepenuhnya!
  - Sertakan AAD (mis. `user_id` + `record_id`) agar ciphertext tidak bisa dipindahkan antar baris database (*confused deputy*).
- **Tanda Tangan Digital & Integritas**: **Ed25519** untuk asymmetric signing; **HMAC-SHA256** untuk symmetric MAC/webhook signature.
- **Perbandingan Rahasia**: Selalu gunakan perbandingan **constant-time** (`crypto.timingSafeEqual`, `hmac.compare_digest`) untuk mencegah timing side-channel attack.

## 2. Manajemen Kunci & Envelope Encryption
- **Envelope Encryption**: Jangan enkripsi jutaan baris langsung dengan Master Key (KMS). Hasilkan Data Encryption Key (DEK) unik per tenant/record untuk mengenkripsi data, lalu enkripsi DEK tersebut dengan Key Encryption Key (KEK) di KMS/Vault.
- **Key Rotation**: Simpan `key_version` (mis. `v1:nonce:tag:ciphertext`) bersama ciphertext agar kunci baru bisa langsung dipakai untuk penulisan sementara kunci lama masih bisa mendekripsi data historis sampai re-encrypt selesai.
- **Zero Hardcoded Secrets**: Kunci tidak pernah masuk Git, log, stack trace, atau image Docker.

## 3. Standar Output
- Tunjukkan contoh kode yang menggunakan library standar teruji (`node:crypto`, Python `cryptography`, Go `crypto/*`, libsodium), lengkap dengan format penyimpanan `version + nonce + authTag + ciphertext` dan verifikasi tag.
