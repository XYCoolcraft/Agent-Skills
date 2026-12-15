---
name: oidc-idp-keycloak-auth0
title: OAuth 2.1 / OIDC Identity Provider (Keycloak & Auth0)
category: security
weight: 4
summary: Implementasi Identity Provider produksi dengan Keycloak dan Auth0: Authorization Code + PKCE, BFF pattern, token rotation, JWKS caching, realm/tenant hardening.
triggers: keycloak, auth0, oidc, identity provider, pkce, jwks, refresh token rotation, bff auth, oauth2.1
---

# OAuth 2.1 / OIDC Identity Provider (Keycloak & Auth0)

Mengelola identitas pengguna melalui **OAuth 2.1 + OpenID Connect (OIDC)** pada **Keycloak** (open-source self-hosted) atau **Auth0** (managed) menghindari jebakan keamanan fatal dari membangun sistem login sendiri—asalkan alur grant, penyimpanan token, dan validasi JWT diterapkan dengan disiplin ketat.

## 1. Alur Grant Modern (OAuth 2.1 Compliant)
- **Wajib `Authorization Code Flow + PKCE (S256)`** untuk semua aplikasi web SPA, mobile native, dan desktop. **Larang total** `Implicit Flow` (`response_type=token`) dan `Resource Owner Password Credentials (ROPC)` yang sudah dideprekasi!
- **Machine-to-Machine (M2M)**: Gunakan `Client Credentials Grant` dengan `private_key_jwt` (bukan static `client_secret` bila memungkinkan) dan scope minimal.
- **Penyimpanan Token di Browser (BFF Pattern)**: Hindari menyimpan `access_token` atau `refresh_token` di `localStorage` (rentan dicuri oleh satu celah XSS). Pola paling aman untuk web app adalah **Backend-for-Frontend (BFF)**: backend menyimpan token dan mengeluarkan cookie sesi `HttpOnly; Secure; SameSite=Lax` ke browser.

## 2. Token Lifecycle, Rotation & Validasi Server
- **Short-Lived Access Token**: Masa berlaku `5–15 menit` (JWT bertanda tangan RS256/ES256).
- **Refresh Token Rotation + Reuse Detection**: Setiap kali refresh token dipakai, IdP menerbitkan refresh token baru dan membatalkan yang lama. Jika token lama dipakai lagi (tanda pencurian!), IdP langsung mencabut seluruh *token family* sesi tersebut!
- **Validasi JWT di Resource Server (Wajib Cek Semua Klaim)**:
  1. Verifikasi signature memakai **JWKS endpoint** (`/.well-known/jwks.json`) dengan caching lokal + auto-refresh saat `kid` baru muncul (mendukung key rotation tanpa downtime).
  2. Tolak `alg: none` dan pin algoritma yang diizinkan (`["RS256", "ES256"]`).
  3. Verifikasi eksak `iss` (issuer), `aud` (audience khusus API Anda — cegah token dari app lain dipakai di API ini!), `exp`, dan `nbf`.

## 3. Hardening Keycloak Produksi
- **Pisahkan Realm**: Jangan pernah menaruh pengguna aplikasi di realm `master`! Buat realm khusus (mis. `prod-app`) dengan `Brute Force Detection` aktif, kebijakan password kuat, dan MFA (WebAuthn/TOTP) wajib untuk role admin.
- **Konfigurasi Reverse Proxy & HA**: Jalankan Keycloak dengan `--proxy-headers=xforwarded`, `KC_HOSTNAME_STRICT=true`, Infinispan distributed cache (atau JDBC ping di Kubernetes), dan **jangan** ekspos `/admin` dan `/metrics` ke internet publik (batasi via WAF/VPN!).
- **Infrastructure as Code**: Jangan klik-klik konfigurasi Keycloak/Auth0 secara manual di produksi! Kelola Realm/Client/Roles dengan **Terraform (`keycloak` / `auth0` provider)** atau `keycloak-config-cli`.

## 4. Failure Modes & Mitigasi
- **Open Redirect / Account Takeover**: Wildcard berbahaya di `Valid Redirect URIs` (`https://*.example.com/*` atau `*`). Selalu daftarkan exact URI (`https://app.example.com/auth/callback`).
- **Token Bloat (> 8KB Header Limit)**: Memasukkan ratusan granular permission ke dalam JWT memicu error `431 Request Header Fields Too Large` di Nginx/ALB. Simpan hanya `sub`, `org_id`, dan role kasar di JWT; cek permission detail di database/Redis/OpenFGA.

## 5. Standar Output
- Sajikan konfigurasi OIDC Client (PKCE, exact redirect URI, token TTL), kode validasi JWKS + `iss`/`aud` di backend, serta checklist hardening realm Keycloak atau Auth0 Actions.
