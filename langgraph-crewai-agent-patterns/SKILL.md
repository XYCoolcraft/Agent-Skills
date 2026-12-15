---
name: langgraph-crewai-agent-patterns
title: LangGraph, CrewAI & AutoGen Production Agent Patterns
category: ai
weight: 3
summary: Arsitektur agen AI deterministik & stateful: graf berstatus (LangGraph), checkpointing, human-in-the-loop interrupt, supervisor-worker, budget guard, dan replay debugging.
triggers: langgraph, crewai, autogen, stateful agent, supervisor agent, human in the loop, agent workflow, checkpointer
---

# LangGraph, CrewAI & AutoGen Production Agent Patterns

Agen otonom bebas (*open-ended ReAct loop*) sering terjebak dalam *infinite loop*, menghabiskan ratusan ribu token, dan sulit di-debug di produksi. Rekayasa agen produksi memperlakukan alur agen sebagai **state machine eksplisit** dengan batas eksekusi ketat, *checkpointing* persisten, dan titik interupsi manusia.

## 1. Memilih Framework & Pola Arsitektur
- **LangGraph**: pilihan utama untuk sistem produksi kompleks yang butuh kontrol graf halus (siklus terkontrol, *conditional edges*, *time-travel checkpoint* ke PostgreSQL, *human-in-the-loop* `interrupt()`), dan *streaming* token per node.
- **CrewAI**: cocok untuk prototipe cepat alur kerja berbasis peran (*Role-Goal-Backstory*) berpola sekuensial/hierarkis, namun bungkus tugas kritis dengan *Flows* terstruktur agar deterministik.
- **AutoGen (v0.4+ Actor/Event-driven)**: kuat untuk kolaborasi multi-agen asinkron, eksekusi kode dalam kontainer Docker terisolasi, dan *group chat* dengan selektor pembicara terprogram.
- **Aturan Emas**: jika alur kerja bisa diselesaikan dengan **DAG deterministik + 2 panggilan LLM terstruktur**, JANGAN buat multi-agen otonom.

## 2. Desain State & Checkpointing (LangGraph Pattern)
```python
from typing import Annotated, TypedDict, Literal
from langgraph.graph import StateGraph, END
from langgraph.graph.message import add_messages
from langgraph.types import interrupt

class AgentState(TypedDict):
    messages: Annotated[list, add_messages]
    plan: list[str]
    step_count: int
    token_budget_left: int
    approval_status: Literal["pending", "approved", "rejected"]

def guard_router(state: AgentState) -> str:
    if state["step_count"] >= 8 or state["token_budget_left"] <= 0:
        return "fallback_summary"
    if state["approval_status"] == "pending":
        return "human_review"
    return "execute_tool"
```
- **Idempotensi & Persistence**: gunakan `PostgresSaver` / `AsyncPostgresSaver` dengan `thread_id` unik per sesi agar agen dapat dijeda berjam-jam menunggu persetujuan manusia (`interrupt()`), lalu dilanjutkan tepat di node yang sama (`Command(resume=...)`) tanpa mengulang panggilan API berbayar.

## 3. Enam Pola Multi-Agen yang Teruji di Produksi
1. **Router / Triage**: model cepat/murah (Haiku/Flash/8B) mengklasifikasikan intensi → rute ke sub-graf spesialis.
2. **Supervisor–Worker**: agen supervisor memecah tugas, mendelegasikan ke worker dengan *subset tool* terbatas (mencegah *tool bloat*), dan memvalidasi hasil.
3. **Plan-and-Execute**: pisahkan fase perencanaan (model reasoning) dari eksekusi langkah (model cepat) + *re-planner* hanya bila langkah gagal.
4. **Evaluator–Optimizer (Reflection)**: generator menghasilkan draf → evaluator deterministik (linter/unit test/schema check) + LLM-as-judge memberi umpan balik terstruktur → loop maksimal 2–3 iterasi.
5. **Map-Reduce (`Send` API)**: pecah daftar dokumen/item ke N worker paralel secara dinamis, lalu gabungkan hasilnya di node reducer.
6. **Human-in-the-Loop Gate**: jeda wajib sebelum aksi eksternal berdampak tinggi (kirim email, refund, deploy, mutasi DB).

## 4. Failure Modes & Observability
- **Infinite Tool Loop**: cegah dengan `recursion_limit`, deteksi pemanggilan tool identik berulang (hash argumen), dan *circuit breaker* per tool.
- **Context Rot pada Multi-Turn**: lakukan *state compaction* (ringkas pesan lama, simpan hanya hasil terstruktur di state, buang payload JSON mentah tool setelah diekstrak).
- **Tracing Wajib**: instrumenkan setiap node, latensi, token, dan transisi state ke OpenTelemetry / Langfuse / LangSmith untuk *replay* deterministik saat insiden.

## 5. Standar Output
Sajikan diagram graf state (Mermaid), definisi skema `TypedDict`/Pydantic state, implementasi node + conditional edge + checkpointer, serta tabel guardrail (max steps, timeout, fallback, dan metrik evaluasi).
