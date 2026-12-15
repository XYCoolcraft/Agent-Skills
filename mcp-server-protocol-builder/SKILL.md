---
name: mcp-server-protocol-builder
title: Model Context Protocol (MCP) Server & Client Engineering
category: code
weight: 3
summary: Perancangan server & client MCP produksi (TypeScript/Python SDK): Tools, Resources, Prompts, stdio vs Streamable HTTP, autentikasi OAuth 2.1, dan mitigasi keamanan.
triggers: mcp server, model context protocol, fastmcp, mcp sdk, mcp tools resources, stdio mcp, streamable http mcp
---

# Model Context Protocol (MCP) Server & Client Engineering

Model Context Protocol (MCP) menstandarkan cara host AI (Claude Desktop, Cursor, IDE, agen kustom) terhubung ke data dan aksi eksternal melalui JSON-RPC 2.0. Server MCP yang buruk—schema ambigu, *stdout* tercemar log, atau tanpa batas otorisasi—membuat LLM salah memanggil tool atau membuka celah *prompt injection*.

## 1. Arsitektur Primitif MCP (Jangan Dicampuradukkan)
- **Tools** (*model-controlled*): fungsi yang dipanggil LLM untuk aksi atau kueri terparameter (mis. `search_invoices`, `create_jira_issue`). Wajib menyertakan JSON Schema ketat (`zod` di TS / `Pydantic` di Python) + anotasi perilaku (`readOnlyHint`, `destructiveHint`, `idempotentHint`).
- **Resources** (*application-controlled*): data *read-only* beralamat URI (`db://prod/schema/orders`, `file:///logs/app.log`) yang bisa dilampirkan klien ke konteks atau di-subscribe untuk pembaruan.
- **Prompts** (*user-controlled*): template alur kerja berparameter (slash command) yang dipilih eksplisit oleh pengguna.

## 2. Pemilihan Transport & Aturan Emas `stdio`
- **Local (`stdio`)**: klien menjalankan server sebagai *child process*. **ATURAN MUTLAK**: `stdout` eksklusif untuk frame JSON-RPC! Segala `console.log()` atau `print()` ke `stdout` akan merusak protokol seketika. Arahkan semua log ke `stderr` (`console.error` / `logging.StreamHandler(sys.stderr)`).
- **Remote (`Streamable HTTP`)**: pengganti SSE legacy untuk server jarak jauh/multi-tenant. Mendukung endpoint tunggal `/mcp` (POST untuk request JSON-RPC, GET opsional untuk stream SSE server-to-client), *session ID* (`Mcp-Session-Id`), dan *resumability*. Wajib pakai **OAuth 2.1 + PKCE** serta validasi header `Origin` untuk mencegah *DNS rebinding*.

## 3. Pola Implementasi Produksi (Python FastMCP / TypeScript SDK)
```python
from mcp.server.fastmcp import FastMCP
from pydantic import BaseModel, Field
import sys, logging

logging.basicConfig(stream=sys.stderr, level=logging.INFO)
mcp = FastMCP("inventory-mcp")

class StockQuery(BaseModel):
    sku: str = Field(..., pattern=r"^[A-Z0-9-]{4,24}$", description="Kode SKU unik produk")
    warehouse_id: str = Field("WH-JKT", description="ID gudang (default WH-JKT)")

@mcp.tool(annotations={"readOnlyHint": True, "idempotentHint": True})
async def check_stock(params: StockQuery) -> dict:
    """Cek stok real-time dan reservasi aktif untuk satu SKU di gudang tertentu."""
    # Validasi + query DB ber-timeout; kembalikan payload ringkas (<4KB)
    return {"sku": params.sku, "available": 42, "reserved": 5, "updated_at": "2026-12-15T00:00:00Z"}
```
- **Desain Deskripsi Tool untuk LLM**: tulis docstring yang menjawab *kapan memanggil*, *format argumen*, dan *apa yang dikembalikan*. Batasi jumlah tool per server (idealnya 5–15 tool kohesif); terlalu banyak tool (>40) menurunkan akurasi *tool selection* dan membengkakkan token sistem.
- **Error yang Actionable**: kembalikan `isError: true` dengan pesan diagnostik yang membantu LLM memperbaiki argumen (mis. *"SKU 'abc' tidak valid; gunakan format huruf kapital seperti 'SKU-1024'"*), bukan stack trace mentah.

## 4. Keamanan & Mitigasi Ancaman MCP
1. **Tool Poisoning & Rug-Pull**: jangan pernah memuat deskripsi tool dinamis dari input tak tepercaya; pin versi server pihak ketiga dan audit metadata tool.
2. **Path Traversal & SSRF**: sanitasi URI resource dan path file dengan `realpath` + *allowlist* direktori; blokir IP metadata cloud (`169.254.169.254`) pada tool fetcher HTTP.
3. **Prinsip Least Privilege & Human-in-the-Loop**: pisahkan token read-only dan write; wajibkan konfirmasi klien/pengguna untuk tool dengan `destructiveHint: true` (delete, transfer dana, eksekusi SQL mutasi).
4. **Pagination & Output Truncation**: batasi hasil query (mis. max 50 baris + `next_cursor`) agar respons tool tidak membanjiri context window LLM.

## 5. Standar Output
Berikan struktur proyek MCP lengkap, kode server dengan validasi skema ketat, konfigurasi klien (`claude_desktop_config.json` / `.cursor/mcp.json`), serta perintah pengujian via `@modelcontextprotocol/inspector`.
