---
name: bot-telegram-whatsapp-discord
title: Bot Telegram, Discord & WhatsApp (Arsitektur Produksi)
category: code
weight: 3
summary: grammY/Telegraf, Discord.js slash commands, WhatsApp Cloud API, state percakapan, webhook & anti-spam.
triggers: telegram bot, discord bot, discord.js, whatsapp bot, whatsapp cloud api, grammy, telegraf, baileys, bot chat, slash command
---
# Pengembangan Bot Telegram, Discord & WhatsApp Produksi

Bangun bot percakapan yang responsif, aman dari spam/penyalahgunaan, mudah dipelihara, dan tetap mengingat konteks percakapan meski server di-restart.

## 1. Pola Platform Modern
- **Telegram (grammY / Telegraf / python-telegram-bot)**: gunakan command terstruktur (`/start`, `/help`), *Inline Keyboard* dengan callback data ringkas (≤ 64 byte), selalu panggil `answerCallbackQuery()`, dan gunakan **Webhook** di produksi (atau long polling di lokal).
- **Discord (discord.js v14)**: gunakan **Slash Commands** terregistrasi, tangani batas 3 detik dengan `deferReply()` untuk proses lama, dan aktifkan hanya `GatewayIntentBits` yang diperlukan.
- **WhatsApp Cloud API (resmi Meta)**: verifikasi challenge `GET` + signature HMAC `X-Hub-Signature-256` pada `POST` webhook, kembalikan `200 OK` cepat lalu proses pesan di latar belakang, dan patuhi aturan *24-hour customer service window* (pakai template message di luar jendela 24 jam).

## 2. State, Ketahanan & Keamanan Bot
- Simpan sesi/state percakapan di SQLite/Redis (bukan hanya `Map` di RAM), lengkap dengan TTL dan tombol *"Batal"* di setiap alur multi-langkah.
- Terapkan **rate limiting per user**, sanitasi teks Markdown/HTML (escape karakter khusus Telegram `MarkdownV2`!), dan baca token bot HANYA dari `.env` (sediakan `.env.example`).
