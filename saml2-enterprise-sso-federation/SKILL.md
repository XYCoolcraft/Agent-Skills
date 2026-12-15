---
name: saml2-enterprise-sso-federation
title: SAML 2.0 Enterprise SSO Federation & Hardening
category: security
weight: 4
summary: Implementasi Service Provider (SP) SAML 2.0 untuk B2B Enterprise SSO (Okta, Entra ID, ADFS): XML signature validation, anti-XSW, JIT provisioning, SCIM, dan cert rotation.
triggers: saml, saml 2.0, enterprise sso, idp metadata, acs url, xml signature wrapping, scim provisioning, okta saml
---

# SAML 2.0 Enterprise SSO Federation & Hardening

Untuk menjual produk B2B SaaS ke korporasi/perbankan/pemerintahan, dukungan **SAML 2.0 Enterprise SSO** (integrasi ke Microsoft Entra ID, Okta, OneLogin, Ping, ADFS) adalah syarat wajib. Namun, parser XML SAML memiliki sejarah panjang kerentanan kritis bila tidak diimplementasikan dengan ketat.

## 1. Alur SAML 2.0 SP-Initiated & Konfigurasi Inti
- **Utamakan SP-Initiated SSO**: Pengguna memasukkan email di halaman login -> aplikasi mencocokkan domain email ke tenant SSO -> mengarahkan ke IdP dengan `AuthnRequest` (berisi `ID` acak) -> IdP memposting `SAMLResponse` ke **ACS URL** (`POST /sso/saml/:tenantId/acs`).
- **Hati-hati IdP-Initiated SSO**: Tidak memiliki `InResponseTo` sehingga rentan *Login CSRF*. Nonaktifkan secara default kecuali pelanggan enterprise benar-benar mewajibkan, dan validasi `RelayState` secara ketat terhadap daftar URL relatif yang diizinkan (cegah Open Redirect!).
- **Metadata Exchange**: Sediakan endpoint SP Metadata XML standar (`/sso/saml/:tenantId/metadata.xml`) berisi `EntityID`, `AssertionConsumerService` (HTTP-POST binding), dan sertifikat enkripsi/signing SP.

## 2. Keamanan XML & Anti-Vulnerability (Wajib!)
1. **Cegah XML Signature Wrapping (XSW)**: Gunakan library SAML teruji (`@node-saml/node-saml`, `crewjam/saml` Go, `python3-saml`) yang memvalidasi signature terhadap **elemen `<Assertion>` yang persis sama** yang dibaca untuk mengekstrak `NameID` dan atribut — jangan pernah hanya mengecek "apakah ada signature valid di dokumen XML ini".
2. **Matikan XXE & External Entities**: Pastikan parser XML menonaktifkan DTD (`DISALLOW_DOCTYPE_DECL`) dan resolusi entitas eksternal.
3. **Validasi Kondisi Ketat**:
   - Wajib verifikasi `<Audience>` sama persis dengan SP `EntityID` tenant tersebut.
   - Wajib verifikasi `<Recipient>` sama dengan ACS URL.
   - Wajib verifikasi `NotBefore` dan `NotOnOrAfter` (toleransi clock skew maks 2–3 menit).
   - **Replay Protection**: Simpan `Assertion ID` di Redis selama masa berlaku `NotOnOrAfter` dan tolak assertion jika ID yang sama muncul kedua kalinya!
4. **Domain Verification (Cegah Account Takeover Lintas Tenant!)**: Sebelum mengizinkan Tenant A mengaktifkan SSO untuk domain `@bankxyz.co.id`, wajibkan verifikasi kepemilikan domain via DNS TXT record! Tanpa ini, tenant jahat bisa mendaftarkan domain perusahaan lain dan mengambil alih akun penggunanya.

## 3. JIT Provisioning, SCIM 2.0 & Certificate Rotation
- **Attribute Mapping & JIT**: Gunakan `NameID` persisten (ObjectID/immutable ID, bukan email yang bisa berubah saat ganti nama) sebagai external key, dan petakan atribut `email`, `firstName`, `groups`.
- **SCIM 2.0 untuk Deprovisioning**: SAML hanya berjalan saat login—ketika karyawan dipecat, sesi aktif mereka belum tentu langsung mati! Padukan SAML dengan **SCIM 2.0** (`/scim/v2/Users`) agar IdP langsung mengirim `PATCH active: false` dan aplikasi segera mencabut seluruh sesi aktif pengguna tersebut.
- **Dual-Certificate Rollover**: Dukung minimal **2 sertifikat X.509 aktif bersamaan** per tenant SAML agar pelanggan bisa merotasi sertifikat IdP (yang sering kadaluarsa tiap 1–3 tahun) tanpa downtime login.

## 4. Standar Output
- Sajikan diagram alur SP-Initiated SAML, checklist validasi keamanan XML/Assertion/Replay/Domain, skema penyimpanan konfigurasi multi-tenant (dengan dual cert), dan panduan troubleshooting error umum (`Invalid Audience`, `Clock Skew`, `Signature mismatch`).
