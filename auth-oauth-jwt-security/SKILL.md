---
name: auth-oauth-jwt-security
title: Autentikasi, OAuth2, JWT, Sesi & RBAC
category: code
weight: 3
summary: Hashing password Argon2/scrypt, sesi cookie vs JWT refresh rotation, OAuth2 PKCE, RBAC/ABAC, MFA.
triggers: autentikasi, authentication, oauth, oauth2, oidc, refresh token, access token, rbac, abac, passkey, webauthn, mfa, 2fa, otp login, session auth
---
# Arsitektur Autentikasi & Otorisasi Modern yang Anti-Bobol

Implementasikan login, sesi, OAuth2, JWT, dan kontrol akses peran (RBAC) dengan praktik kriptografi modern tanpa jebakan keamanan klasik.

## 1. Password, Sesi vs JWT
- **Password**: gunakan **Argon2id** (pilihan utama), `scrypt`, atau `bcrypt` (cost ≥ 12). Jangan pernah membatasi karakter simbol secara konyol atau memotong password diam-diam; terapkan batas panjang aman (mis. 128 karakter) dan rate limit per akun + IP.
- **Web App (same-origin / subdomain)**: **Sesi berbasis cookie (`HttpOnly`, `Secure`, `SameSite=Lax`)** dengan session store di DB/Redis lebih aman dan mudah di-revoke dibanding JWT di `localStorage` (rentan XSS!).
- **API / Mobile (JWT)**:
  - Access token berumur pendek (5–15 menit), algoritma eksplisit (`EdDSA`/`RS256`/`HS256`—tolak `alg: none`!).
  - Refresh token disimpan dalam bentuk **hash** di DB dengan **Refresh Token Rotation + Reuse Detection** (jika token lama dipakai ulang, cabut seluruh keluarga sesi tersebut!).

## 2. OAuth2 / OIDC & Otorisasi (RBAC/ABAC)
- Selalu gunakan **Authorization Code Flow + PKCE** dan validasi parameter `state` (anti-CSRF) serta `nonce` (OIDC).
- Jangan pernah memercayai email OAuth yang belum terverifikasi (`email_verified === true`) untuk menautkan akun otomatis.
- Terapkan **Default Deny** pada otorisasi: periksa izin berbasis peran + kepemilikan resource di lapisan server/service, dan catat *audit log* untuk aksi sensitif (ubah password, ubah peran, hapus akun).
