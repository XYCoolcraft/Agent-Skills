---
name: python-asyncio-uvloop-scale
title: Python asyncio, uvloop & High-Concurrency I/O Engineering
category: code
weight: 3
summary: Skalabilitas backend async Python (FastAPI/Starlette/aiohttp): uvloop, mencegah event loop blocking, TaskGroup & cancellation safety, connection pooling, dan backpressure.
triggers: asyncio, uvloop, python async, event loop blocking python, taskgroup, httpx async, asyncpg, uvicorn workers
---

# Python asyncio, uvloop & High-Concurrency I/O Engineering

Python `asyncio` dipadukan dengan **`uvloop`** (implementasi Cython di atas `libuv`) mampu melayani ribuan koneksi I/O konkuren per worker dengan latensi sangat rendah—tetapi satu panggilan sinkron yang menyelip di dalam `async def` akan membekukan seluruh concurrency worker tersebut.

## 1. Musuh Utama: Blocking the Event Loop
Di dalam `async def`, **dilarang** memanggil library sinkron (`requests.get`, `psycopg2`, `time.sleep`, `open().read()` file besar, atau `pandas`/`PIL` CPU-heavy).
- **Gunakan Driver Native Async**: **`asyncpg`** (Postgres), **`httpx.AsyncClient`** / **`aiohttp`** (HTTP), **`redis.asyncio`**, **`motor`** (MongoDB).
- **Jika Terpaksa Memanggil Fungsi Sync**: Bungkus dengan `await asyncio.to_thread(blocking_fn, arg)` (menggunakan `ThreadPoolExecutor`), atau untuk tugas CPU-bound berat (melampaui GIL), delegasikan ke **`ProcessPoolExecutor`** / worker terpisah (Celery/Dramatiq).
- **Deteksi Otomatis di Dev/Staging**: Jalankan dengan `PYTHONASYNCIODEBUG=1` dan set `loop.slow_callback_duration = 0.05` (50ms) agar setiap coroutine yang memblokir event loop langsung tercatat sebagai warning!

## 2. Structured Concurrency, Cancellation & Backpressure
- **Gunakan `asyncio.TaskGroup()` (Python 3.11+)** alih-alih `asyncio.create_task()` liar (*fire-and-forget*): jika satu task gagal, TaskGroup otomatis membatalkan task saudara dan memastikan tidak ada *orphaned task* atau exception yang hilang diam-diam!
- **Jaga Referensi Background Tasks**: Jika benar-benar membuat background task di luar TaskGroup, simpan referensinya di sebuah `set` (`background_tasks.add(task); task.add_done_callback(background_tasks.discard)`) — jika tidak, Garbage Collector Python dapat menghancurkan task yang masih berjalan!
- **Batasi Concurrency dengan `asyncio.Semaphore`**: Jangan jalankan `asyncio.gather(*[fetch(u) for u in 10_000_urls])` sekaligus (akan menghabiskan FD dan men-DDoS downstream!). Gunakan `Semaphore(50)` dan `asyncio.timeout(10)`:

```python
import asyncio, httpx

async def fetch_all(urls: list[str], client: httpx.AsyncClient, max_conc: int = 30) -> list[int]:
    sem = asyncio.Semaphore(max_conc)
    results: list[int] = []

    async def _one(url: str) -> None:
        async with sem, asyncio.timeout(5.0):
            resp = await client.get(url)
            results.append(resp.status_code)

    async with asyncio.TaskGroup() as tg:
        for u in urls:
            tg.create_task(_one(u))
    return results
```

## 3. Connection Pooling & Deployment Uvicorn/Gunicorn
- **Reuse Client via Lifespan**: Buat **satu** instance `httpx.AsyncClient(limits=httpx.Limits(max_connections=100))` dan **satu** `asyncpg.create_pool(min_size=5, max_size=20)` pada `lifespan` startup aplikasi (JANGAN pernah membuat `AsyncClient()` baru di dalam setiap HTTP request!).
- **Worker Sizing di Container**: Jalankan `uvicorn app.main:app --loop uvloop --http httptools --workers <N> --limit-concurrency 500 --timeout-graceful-shutdown 30` dengan `N = jumlah vCPU` (atau di Kubernetes, 1–2 worker per pod lalu scale horizontal lewat HPA agar isolasi RAM dan scheduling lebih bersih).

## 4. Failure Modes & Mitigasi
- **Menelan `asyncio.CancelledError`**: Jangan pernah menulis `except BaseException:` (atau `except asyncio.CancelledError:` tanpa `raise` ulang) karena merusak timeout dan graceful shutdown server!
- **Pool Exhaustion saat Load Spike**: Total koneksi DB = `replicas × workers × pool_max_size`. Pastikan angka ini jauh di bawah `max_connections` Postgres (atau lewatkan melalui PgBouncer).

## 5. Standar Output
- Sajikan kode async terstruktur (`TaskGroup`, `Semaphore`, `asyncio.timeout`, shared `lifespan` client/pool), perintah produksi `uvicorn --loop uvloop`, dan konfigurasi deteksi slow callback.
