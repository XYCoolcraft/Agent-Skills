---
name: r-tidyverse-shiny-analytics
title: R Statistical Computing, Tidyverse, Tidymodels & Production Shiny
category: data
weight: 3
summary: Analitik statistik & aplikasi web interaktif dengan R modern: dplyr/data.table, ggplot2 publikasi, tidymodels, arsitektur Shiny modular (golem/bslib/async), dan manajemen lingkungan renv.
triggers: r tidyverse, shiny app, ggplot2, tidymodels, dplyr, data.table, r statistics, golem shiny
---

# R Statistical Computing, Tidyverse, Tidymodels & Production Shiny

R tetap menjadi lingkungan terunggul untuk pemodelan statistik mendalam (ekonometrika, biostatistika, *mixed-effects models* `lme4`, desain survei kompleks `survey`, analisis survival) serta pembuatan visualisasi berstandar publikasi ilmiah (`ggplot2`) dan aplikasi analitik interaktif (`Shiny`). Namun kode R yang ditulis seperti skrip ad-hoc tanpa manajemen dependensi dan modularitas akan rapuh di produksi.

## 1. Manipulasi Data Modern & Kecepatan Ekstrem
- **Tidyverse (`dplyr` 1.1+ / `tidyr` / `purrr`)**: gunakan *native pipe* `|>` (R 4.1+), `.by` untuk grouping inline bebas lupa `ungroup()`, `across()` untuk transformasi multi-kolom, serta `join_by()` untuk *inequality/rolling joins* (sangat kuat untuk *point-in-time joins*!).
- **Skala Besar (>5–50 Juta Baris)**: gunakan **`data.table`** (mutasi *in-place* `:=`, zero-copy) atau **`duckplyr` / `arrow`** (query *lazy* langsung di atas file Parquet tanpa memuat seluruh data ke RAM!).
```r
library(dplyr)
# Native pipe + per-operation grouping (.by) + across() modern
summary_tbl <- orders |>
  filter(status == "completed", order_date >= as.Date("2026-01-01")) |>
  summarise(
    n_orders = n(),
    across(c(revenue, margin), list(sum = \(x) sum(x, na.rm = TRUE), med = \(x) median(x, na.rm = TRUE))),
    .by = c(region, segment)
  ) |>
  arrange(desc(revenue_sum))
```

## 2. Visualisasi Publikasi (`ggplot2`) & Pemodelan (`tidymodels` / `fixest`)
- **Grammar of Graphics**: bangun plot berlapis yang siap terbit (*theme_minimal*, anotasi langsung daripada legenda ramai, palet ramah buta warna `viridis`/`Okabe-Ito`, ekspor vektor `svglite`/`cairo_pdf` dengan ukuran font konsisten).
- **Pemodelan Statistik & ML**:
  - Ekonometrika/Panel/DiD super cepat: **`fixest`** (`feols`, `sunab` untuk staggered DiD) + `marginaleffects` untuk interpretasi efek marginal.
  - Machine Learning terstruktur bebas leakage: **`tidymodels`** (`rsample` split/CV → `recipes` preprocessing dalam fold → `parsnip` model → `workflows` → `tune`).

## 3. Arsitektur Production Shiny (Anti-Spaghetti)
Aplikasi Shiny yang menumpuk 2.000 baris di satu `app.R` mustahil dirawat dan memblokir semua pengguna saat satu query berat berjalan.
- **Modularisasi (`moduleServer` + `NS(id)`) & Packaging (`golem` / `rhino`)**: bungkus aplikasi sebagai R package dengan unit test (`testthat` + `shinytest2`).
- **UI Modern (`bslib`)**: pakai `page_sidebar`, `layout_columns`, `value_box`, dan `card(full_screen = TRUE)` daripada `shinydashboard` lawas.
- **Reaktivitas Bersih**: pisahkan data mentah (`reactive`), pemicu tombol (`bindEvent`), dan caching mahal (`bindCache(input$region, input$year)`). Untuk proses >3 detik (query DB/simulasi), gunakan **ExtendedTask + `mirai`/`promises`** agar proses R *single-threaded* tidak membekukan sesi pengguna lain!

## 4. Reproducibility & Deployment
- **WAJIB `renv`** (`renv::init()` / `renv::snapshot()`): mengunci versi eksak seluruh paket R di `renv.lock`.
- Deploy ke produksi melalui **Docker** (`rocker/r-ver`) + **ShinyProxy** (isolasi kontainer per pengguna + autentikasi OIDC) atau **Posit Connect**.

## 5. Standar Output
Berikan skrip R modern (`|>` + `.by` / `arrow`/`duckdb`), visualisasi `ggplot2` atau spesifikasi model `fixest`/`tidymodels`, arsitektur Shiny modular (`bslib` + `bindCache` + `ExtendedTask`), serta konfigurasi `renv` & `Dockerfile`.
