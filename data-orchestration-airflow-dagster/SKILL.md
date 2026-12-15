---
name: data-orchestration-airflow-dagster
title: Apache Airflow & Dagster Data Pipeline Orchestration
category: data
weight: 3
summary: Orkestrasi data pipeline produksi dengan Apache Airflow 2/3 (TaskFlow, Dynamic Task Mapping, Deferrable Operators) dan Dagster (Software-Defined Assets, partitions, sensors).
triggers: apache airflow, airflow dag, dagster, software defined assets, taskflow api, deferrable operator, data orchestration
---

# Apache Airflow & Dagster Data Pipeline Orchestration

**Apache Airflow** (task-centric) dan **Dagster** (asset-centric) mengatur ribuan jadwal ETL/ELT, pelatihan model ML, dan pelaporan data. Kesalahan desain paling umum adalah menjadikan orchestrator sebagai mesin pemroses data (OOM) atau menulis DAG yang tidak idempoten saat di-backfill.

## 1. Memilih Airflow vs Dagster
- **Apache Airflow**: Standar industri dengan ratusan provider matang (AWS/GCP/Snowflake/BigQuery/Spark), cocok untuk orkestrasi infrastruktur lintas sistem dan tim besar yang sudah familiar dengan DAG.
- **Dagster**: Unggul secara arsitektur melalui **Software-Defined Assets (SDA)** — setiap tabel/dataset dimodelkan secara deklaratif lengkap dengan *data lineage*, *data quality Asset Checks*, partisi waktu otomatis, dan pengujian lokal sangat mudah (tanpa harus menyalakan Docker Postgres/Scheduler berat).

## 2. Best Practices Apache Airflow Produksi
- **Orchestrator Bukan Compute Engine**: Jangan memproses CSV 10GB dengan Pandas di dalam Airflow Worker! Gunakan Airflow untuk memicu eksekusi di Spark, BigQuery, dbt, atau **`KubernetesPodOperator`**.
- **Top-Level DAG Code Harus Ringan (< 1 detik)**: Scheduler mem-parse semua file DAG setiap ~30 detik. **DILARANG** melakukan query DB, panggilan HTTP, atau `Variable.get()` di level modul global! Taruh seluruh panggilan tersebut di dalam fungsi `@task` atau pakai Jinja template `{{ var.value.my_key }}`.
- **Idempotency & Logical Date**: Setiap run harus aman dijalankan ulang untuk tanggal historis mana pun (`backfill`). Gunakan `logical_date` / `data_interval_start`, bukan `datetime.now()`, dan pakai pola **DELETE-INSERT per partisi tanggal** atau `MERGE`.
- **Deferrable Operators (`deferrable=True`)**: Untuk sensor yang menunggu file S3 atau job Snowflake selesai, wajib pakai Deferrable Operator (asyncio Triggerer) agar tidak menahan slot worker selama berjam-jam!

```python
from datetime import datetime
from airflow.decorators import dag, task

@dag(schedule="@daily", start_date=datetime(2026, 1, 1), catchup=False, max_active_runs=1,
     default_args={"retries": 3, "retry_exponential_backoff": True})
def daily_revenue_mart():
    @task
    def extract_partition(data_interval_start=None) -> str:
        ds = data_interval_start.strftime("%Y-%m-%d")
        return f"s3://data-lake/raw/orders/dt={ds}/"

    @task
    def load_warehouse(s3_uri: str):
        # Idempotent partition overwrite di warehouse
        ...

    load_warehouse(extract_partition())

daily_revenue_mart()
```

## 3. Best Practices Dagster Produksi
- **Modelkan sebagai `@asset` + `PartitionsDefinition`**: Gunakan `DailyPartitionsDefinition` untuk pelacakan status materialisasi per hari dan backfill selektif dari UI.
- **Asset Checks & Freshness Policies**: Pasang `@asset_check` (mis. `row_count > 0`, `null_rate < 0.01`) agar data korup langsung menghentikan downstream mart sebelum merusak dashboard eksekutif.
- **I/O Managers & Resources**: Pisahkan logika transformasi bisnis dari konektor storage (S3/Parquet/DuckDB/BigQuery) agar unit test bisa dijalankan in-memory dalam milidetik.

## 4. Failure Modes & Mitigasi
- **XCom Overload (Airflow)**: Mengirim DataFrame/JSON besar lewat XCom memenuhi database metadata Postgres Airflow -> simpan data perantara di S3/GCS dan kirim hanya URI path di XCom.
- **Catchup Storm**: Menambahkan DAG baru dengan `start_date` 2 tahun lalu tanpa `catchup=False` memicu 730 run serentak yang melumpuhkan cluster!

## 5. Standar Output
- Sajikan kode DAG TaskFlow (Airflow) atau `@asset` + `@asset_check` (Dagster) yang idempoten berbasis partisi tanggal, pemisahan compute, serta strategi alerting kegagalan (Slack/PagerDuty callback).
