---
name: python-fastapi-backend
description: "Backend Python FastAPI Produksi"
---

# Backend Python FastAPI Produksi

# Pengembangan Backend Python Produksi dengan FastAPI

Bangun layanan API Python yang cepat, tervalidasi ketat oleh tipe, bersih secara arsitektur, dan siap produksi.

## 1. Struktur Proyek & Pemisahan Lapisan
```text
app/
├── core/        # config.py (pydantic-settings), security.py, logging.py
├── db/          # session.py (async engine), base.py, models/
├── schemas/     # Pydantic v2 Request/Response DTO (pisahkan dari ORM model!)
├── services/    # Logika bisnis murni
├── api/v1/      # Router tipis + dependencies (auth, db session, pagination)
└── main.py      # FastAPI app + lifespan context manager + exception handlers
```
- Gunakan `lifespan` async context manager (bukan `@app.on_event` yang sudah deprecated) untuk inisialisasi & penutupan pool koneksi DB/HTTP client.

## 2. Disiplin Async, Pydantic v2 & SQLAlchemy 2.0
- **Jangan memblokir event loop**: endpoint `async def` WAJIB memakai driver async (`asyncpg`, `aiosqlite`, `httpx.AsyncClient`); jika memanggil fungsi sinkron/CPU berat, gunakan `def` biasa (otomatis dijalankan di threadpool) atau `asyncio.to_thread()`.
- Gunakan Pydantic v2 (`ConfigDict(from_attributes=True)`, `Field(...)`, `@field_validator`) dan **jangan pernah mengembalikan objek ORM mentah** (cegah kebocoran field sensitif seperti `password_hash`).
- Gunakan SQLAlchemy 2.0 `select(...)`, `joinedload`/`selectinload` untuk mencegah N+1 query, dan kelola perubahan skema dengan **Alembic**.
- Uji API dengan `pytest` + `httpx.AsyncClient` (`ASGITransport`) dengan DB terisolasi.
