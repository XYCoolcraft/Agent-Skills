---
name: product-analytics-mixpanel-amplitude-posthog
title: Product Analytics: Tracking Plan, Funnel & Cohort (Mixpanel/Amplitude/PostHog)
category: business
weight: 3
summary: Playbook instrumentasi & analisis produk digital: desain Event Tracking Plan, North Star Metric, analisis Funnel, Retention Cohort, Power User Curve, dan tata kelola data produk.
triggers: product analytics, mixpanel, amplitude, posthog, tracking plan, retention cohort, north star metric, event tracking
---

# Product Analytics: Tracking Plan, Funnel & Cohort (Mixpanel/Amplitude/PostHog)

Memasang SDK analitik tanpa **Tracking Plan** hanya menghasilkan ratusan *event* kotor bernama acak yang tidak bisa dipercaya manajemen. Gunakan playbook ini untuk merancang arsitektur *Product Analytics* yang bersih, tajam, dan langsung memandu keputusan pertumbuhan produk.

## 1. Desain Tracking Plan yang Bersih (Taxonomy Standard)
Terapkan konvensi penamaan **Object + Past-Tense Verb** yang konsisten (mis. `snake_case` atau `Title Case`, pilih satu saja untuk seluruh aplikasi):
- *Contoh Benar*: `signup_completed`, `workspace_created`, `invoice_sent`, `checkout_failed`, `subscription_upgraded`.
- *Contoh Salah*: `click_button_blue`, `btnSubmit`, `page1_done` (terlalu terikat UI; rusak saat desain berubah).
- **Event Properties vs User Properties**:
  - *Event Properties* (konteks saat kejadian): `plan_tier`, `payment_method`, `item_count`, `error_code`, `source_screen`.
  - *User Properties* (atribut melekat pada profil): `company_size`, `role`, `signup_date`, `current_plan`, `ltv_idr`.
- **Identity Resolution**: Pastikan `anonymous_id` sebelum login digabungkan bersih dengan `user_id` (UUID database, **jangan** pakai email/nomor HP sebagai ID primer agar mematuhi privasi & aman saat user ganti email) saat login/signup.

## 2. Empat Analisis Inti Produk (Core Product Reports)

| Jenis Analisis | Pertanyaan Bisnis yang Dijawab | Rumus / Indikator Sehat |
| :--- | :--- | :--- |
| **North Star Metric (NSM)** | Berapa banyak nilai inti yang benar-benar dirasakan pengguna aktif? | Harus mencerminkan *value* + indikator awal *revenue* (mis. *"Jumlah Transaksi Berhasil/Minggu"*, bukan sekadar *Pageviews*) |
| **Activation Funnel** | Di langkah mana pengguna baru paling banyak gugur sebelum mencapai *Aha! Moment*? | Hitung `Step-to-Step Drop-off %` dan `Time to Convert`; pecah berdasarkan kanal akuisisi & perangkat (iOS/Android/Web) |
| **Retention Cohort (N-Day / Unbounded)** | Apakah pengguna terus kembali, atau kurva retensi jatuh ke 0%? | Cari **Flattening Curve** (kurva mendatar di D30/W12 = sinyal kuat *Product-Market Fit*; kurva terus turun ke 0% = *leaky bucket*) |
| **Stickiness & Power User Curve** | Seberapa dalam kebiasaan pemakaian pengguna aktif? | `DAU / MAU` (target SaaS kerja `>= 25%–40%`, aplikasi sosial/harian `>= 50%`) + histogram berapa hari aktif dalam 30 hari |

## 3. Mencari "Aha! Moment" Berbasis Korelasi Retensi
Jangan menebak aksi aktivasi secara intuisi; lakukan analisis korelasi di Mixpanel/Amplitude/PostHog:
1. Bandingkan kelompok pengguna yang **bertahan di Hari ke-30** vs yang **churn**.
2. Cari aksi kunci di 7 hari pertama yang paling kuat membedakan keduanya (contoh klasik: *mengundang >= 2 anggota tim* atau *menyelesaikan >= 3 transaksi dalam 7 hari*).
3. Verifikasi apakah korelasi itu kausal melalui eksperimen *onboarding* yang mendorong pengguna baru melakukan aksi tersebut lebih cepat.

## 4. Tata Kelola Data & Privasi (Data Governance)
- **Anti-PII Leakage**: **Dilarang keras** mengirim password, nomor kartu kredit, NIK, atau data sensitif mentah ke event properties analitik pihak ketiga.
- **Server-Side untuk Event Kritikal**: Kirim *event* finansial & transaksi (`payment_succeeded`, `subscription_renewed`) dari **backend/server**, bukan dari frontend browser (menghindari pemblokiran *ad-blocker* dan manipulasi klien).
- Lakukan audit *Tracking Plan* tiap kuartal: arsipkan *event* usang dan wajibkan QA verifikasi *event* di *staging* sebelum rilis fitur.

## 5. Standar Output
- Sajikan definisi **North Star Metric + Input Metrics Tree**, tabel **Event Tracking Plan** siap serah ke tim Engineering (`Event Name | Trigger | Source (Client/Server) | Event Properties | User Properties`), serta spesifikasi 4 dashboard utama yang wajib dibangun.
