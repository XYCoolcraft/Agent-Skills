---
name: structured-outputs-constrained-decoding
title: Structured Outputs, Constrained Decoding & Grammar-Guided Generation
category: ai
weight: 3
summary: Menjamin output LLM 100% valid secara sintaksis dan skema: JSON Schema constrained decoding, CFG/GBNF, XGrammar/Outlines, Instructor retry, dan mitigasi distorsi penalaran.
triggers: structured output, constrained decoding, json schema llm, outlines, xgrammar, instructor pydantic, gbnf grammar
---

# Structured Outputs, Constrained Decoding & Grammar-Guided Generation

Mengandalkan instruksi prompt *"balas hanya dalam JSON valid"* selalu gagal di skala produksi (~2–8% respons menyertakan markdown fence, koma berlebih, atau field yang hilang). *Constrained decoding* memaksa sampler LLM hanya memilih token yang valid menurut tata bahasa formal (FSM/CFG) pada setiap langkah dekode.

## 1. Mekanisme Constrained Decoding (Token Masking)
Pada tiap langkah inferensi $t$, sebelum `softmax`, mesin *structured generation* menerapkan mask $M_t \in \{0, -\infty\}^{|V|}$ ke vektor logit $z_t$:
$$p(y_t \mid y_{<t}) = 	ext{softmax}(z_t + M_t)$$
- **Finite State Machine (FSM)** (Outlines, vLLM guided decoding): mengompilasi JSON Schema atau Regex menjadi DFA; sangat cepat ($O(1)$ lookup per token dengan precomputed token index), namun tidak mendukung struktur rekursif tak terbatas.
- **Pushdown Automaton / CFG** (XGrammar, llama.cpp GBNF, SGLang compressed FSM): mendukung struktur rekursif (nested JSON/AST/SQL/XML) dengan overhead latensi <50 µs/token berkat *context-independent token mask caching*.

## 2. Perangkap Besar: Degradasi Penalaran (Reasoning Degradation)
Riset (*Let Me Speak Freely*, Tam et al.) membuktikan bahwa memaksa format JSON ketat **sebelum** model berpikir menurunkan akurasi tugas penalaran kompleks (matematika/klasifikasi multi-kriteria) hingga 10–25%.
**Solusi Wajib — Urutan Field "Reason-Then-Answer"**:
```python
from pydantic import BaseModel, Field
from typing import Literal

class ClaimDecision(BaseModel):
    # WAJIB: letakkan analisis/chain-of-thought SEBELUM field keputusan akhir!
    evidence_quotes: list[str] = Field(..., max_length=5, description="Kutipan verbatim dari dokumen")
    reasoning_steps: str = Field(..., max_length=600, description="Analisis singkat aturan vs bukti")
    risk_score: float = Field(..., ge=0.0, le=1.0)
    decision: Literal["approve", "reject", "manual_review"]
```
Karena LLM bersifat autoregresif kiri-ke-kanan, menempatkan `decision` di field pertama memaksa model menebak sebelum menganalisis, lalu merasionalisasi tebakannya di `reasoning_steps`.

## 3. Desain Skema & Validasi Semantik (Instructor / Tool Calling)
Constrained decoding menjamin **validitas sintaksis**, BUKAN **kebenaran semantik** (mis. `end_date < start_date` atau total invoice tidak sama dengan jumlah item).
- **Lapis 1 (Sintaksis)**: pakai native Structured Outputs API (`response_format: {type: "json_schema", strict: true}`) atau XGrammar/Outlines di self-hosted vLLM/SGLang.
- **Lapis 2 (Semantik & Retry Terarah)**: gunakan Pydantic `@model_validator` (mis. via library `instructor`) untuk memvalidasi relasi antar-field; jika gagal, kirim pesan error validator yang spesifik kembali ke LLM (maksimal 2 retry) atau fallback ke model lebih kuat.
- **Hindari Skema Berbahaya**: hindari `additionalProperties: true`, `oneOf` bercabang dalam, atau `pattern` regex eksponensial yang memicu *compilation timeout* FSM. Gunakan `enum`/`Literal` eksplisit dan `anyOf` dangkal untuk field nullable (`T | null`).

## 4. Failure Modes & Optimasi Produksi
1. **Token Loop / Repetitive Whitespace**: beberapa model terjebak mencetak spasi/newline berulang di dalam string JSON. Tetapkan `max_tokens` realistis dan `maxLength` atau batas panjang field di prompt.
2. **Cold-Start Kompilasi Grammar**: skema JSON besar (>100 properti) bisa memakan waktu 1–5 detik saat kompilasi FSM pertama kali. Pre-warm/cache grammar per `schema_hash` di server.
3. **Streaming Partial JSON**: untuk UX responsif, gunakan parser inkremental (`partial-json` / `jiter` / Vercel AI SDK `streamObject`) agar UI merender field yang sudah lengkap tanpa menunggu EOF.

## 5. Standar Output
Berikan definisi skema Pydantic/Zod dengan urutan *reason-then-answer*, validator semantik, konfigurasi constrained decoding (API atau vLLM/SGLang/GBNF), serta test suite kasus tepi (null, enum, array kosong, truncation).
