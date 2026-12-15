---
name: ai-agent-tool-calling
title: Membangun AI Agent, Tool Calling & Guardrails
category: code
weight: 3
summary: Desain skema tool/function calling, loop ReAct, structured output, memori, guardrails & batas biaya.
triggers: ai agent, agen ai, tool calling, function calling, mcp, model context protocol, langgraph, langchain, crewai, autogen, openai agents, react agent
---
# Perancangan AI Agent, Tool Calling & Guardrails Produksi

Bangun AI Agent yang andal, aman, hemat token, dan terprediksi—bukan loop tak terkendali yang boros biaya atau mengeksekusi aksi berbahaya.

## 1. Desain Tool yang Tajam & Tahan Error
- Berikan **nama jelas**, **deskripsi singkat kapan memakai & kapan TIDAK memakai**, serta **skema JSON parameter ketat** (enum, default, batas panjang).
- Kembalikan output tool yang ringkas dan terstruktur; jika tool gagal, kembalikan pesan error yang *actionable* agar agen bisa memperbaiki argumennya (bukan stack trace 200 baris).
- Jaga jumlah tool aktif tetap fokus (5–15 tool per konteks) agar akurasi pemilihan tool tidak merosot.

## 2. Kontrol Loop, Memori & Guardrails
- **Batas keras wajib**: `max_steps` (mis. 8–15), `timeout_ms`, dan `max_tokens/budget` dengan jalur berhenti anggun (*graceful fallback*).
- **Human-in-the-Loop (Konfirmasi)**: setiap aksi berisiko tinggi atau tidak bisa dibatalkan (kirim email eksternal, transaksi uang, hapus data permanen, eksekusi shell) wajib melewati gerbang persetujuan pengguna.
- **Anti Prompt Injection**: pisahkan tegas instruksi sistem vs hasil tool/halaman web; validasi ulang argumen tool di sisi server (izin, path traversal, SSRF) sebelum dieksekusi.
- Catat *trace* lengkap (prompt, tool call, argumen, latensi, token) untuk evaluasi dan debugging.
