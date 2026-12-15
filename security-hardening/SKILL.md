---
name: security-hardening
description: "Keamanan aplikasi web & server"
---

# Keamanan aplikasi web & server

# Hardening Keamanan Aplikasi Web & Server (OWASP Top 10)

Terapkan pertahanan berlapis (*defense in depth*) pada setiap titik masuk data, autentikasi, penyimpanan, dan konfigurasi server.

## 1. Injeksi, XSS, SSRF & Path Traversal
- **SQL/NoSQL Injection**: 100% kueri wajib memakai *parameterized queries* / prepared statements; untuk nama kolom/sort dinamis, gunakan allowlist ketat.
- **Command Injection**: hindari `exec`/shell string; pakai `execFile`/`spawn` dengan array argumen.
- **XSS**: jangan menyisipkan input pengguna ke `innerHTML`/`dangerouslySetInnerHTML`; gunakan `textContent` atau sanitasi ketat (DOMPurify) + Content Security Policy (`CSP`).
- **Path Traversal**: validasi jalur berkas dengan `path.resolve(baseDir, userPath)` dan pastikan hasilnya tetap diawali `baseDir + path.sep` (tolak `..`, null byte, symlink keluar root).
- **SSRF**: blokir akses ke IP privat/loopback/link-local (`127.0.0.0/8`, `10.0.0.0/8`, `169.254.169.254`, `::1`, `fc00::/7`) pada resolusi DNS, validasi ulang pada setiap HTTP redirect.

## 2. Autentikasi, Otorisasi & Manajemen Rahasia
- **Otorisasi (Anti-IDOR)**: pada setiap endpoint CRUD, verifikasi kepemilikan resource di sisi server (`WHERE id = ? AND user_id = ?`), jangan percaya `userId` dari body klien.
- **Password & Token**: hash password dengan Argon2id / scrypt / bcrypt; bandingkan token/HMAC dengan `crypto.timingSafeEqual`; cookie sesi wajib `HttpOnly`, `SameSite=Lax/Strict`, `Secure`.
- **CSRF**: terapkan `SameSite` cookie + validasi header `Origin`/`Referer` atau token CSRF pada request mutasi berbasis cookie.
- **Rahasia**: nol hardcoded secret di kode/git; simpan di env/secret manager, masker di log, dan jangan pernah membocorkan stack trace atau pesan DB mentah ke klien.

## 3. Unggah Berkas, Header & Rate Limiting
- **Upload**: batasi ukuran file, periksa magic bytes/MIME nyata (bukan hanya ekstensi), simpan dengan nama UUID acak di luar webroot yang bisa dieksekusi, dan layani dengan `Content-Disposition: attachment` bila perlu.
- **Security Headers**: `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY` (atau `frame-ancestors`), `Referrer-Policy: strict-origin-when-cross-origin`, dan CORS allowlist spesifik (jangan `*` bersamaan dengan `credentials: true`).
- Terapkan **rate limiting** pada login, OTP, reset password, dan endpoint mahal.
