---
name: workflow-n8n-automation
title: Otomasi Alur Kerja (n8n, Webhook, Cron & Integrasi API)
category: office
weight: 2
summary: Desain workflow n8n/Make/Zapier, webhook aman, retry/error workflow, deduplikasi, integrasi Sheets/WA/Email.
triggers: n8n, zapier, make.com, otomasi workflow, workflow automation, otomatisasi bisnis, cron job, integrasi webhook, otomatisasi whatsapp, otomatisasi email
---
# Otomasi Alur Kerja Bisnis (n8n, Webhook, Cron & API)

Rancang alur otomasi yang benar-benar menghemat jam kerja tim, tahan terhadap kegagalan API pihak ketiga, dan tidak pernah mengirim notifikasi/invoice ganda.

## 1. Arsitektur Workflow yang Rapi & Andal
- **Pola standar**: `Trigger (Webhook / Schedule / Event)` → `Validasi & Normalisasi Data` → `Deduplikasi (cek ID sudah diproses)` → `Logika & Aksi Utama` → `Logging Hasil`.
- **Idempotensi & Anti-Loop**: saat menghubungkan 2 sistem dua arah (mis. Google Sheets ↔ CRM), selalu tandai sumber perubahan atau simpan `external_id` agar tidak memicu *infinite loop* tak berujung!
- **Batching & Rate Limit**: saat memproses ratusan baris, pakai *Split in Batches* + jeda singkat agar tidak terkena blokir rate limit API WhatsApp/Gmail/Notion.

## 2. Error Handling, Keamanan & Dokumentasi
- Wajib pasang **Error Workflow** khusus yang mengirim alert (Telegram/Slack/Email) berisi nama workflow, node yang gagal, pesan error, dan ID item terdampak.
- Amankan endpoint webhook dengan Header Auth / HMAC secret; simpan seluruh API key di Credentials manager (bukan hardcode di node HTTP Request).
- Uji dengan payload nyata, payload kosong/rusak, dan duplikat sebelum mengaktifkan jadwal produksi.
