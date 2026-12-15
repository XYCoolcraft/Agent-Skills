---
name: algorithmic-trading-backtesting
title: Algorithmic Trading, Quantitative Backtesting & Risk Management
category: data
weight: 3
summary: Rekayasa strategi kuantitatif & backtesting anti-overfitting: eliminasi look-ahead & survivorship bias, pemodelan biaya/slippage, Walk-Forward & Purged CV, position sizing, dan guardrail risiko live.
triggers: algorithmic trading, backtesting, quant trading, sharpe ratio, walk forward, purged cv, survivorship bias, kelly criterion
---

# Algorithmic Trading, Quantitative Backtesting & Risk Management

95% strategi trading yang menunjukkan *Sharpe Ratio > 3.0* di backtest hancur dalam bulan pertama live trading. Penyebabnya hampir selalu sama: **look-ahead bias**, **survivorship bias**, **biaya transaksi & slippage tak realistis**, dan **multiple-testing overfitting** (mencari parameter terbaik di data historis yang sama berulang kali).

## 1. Enam Bias Mematikan yang WAJIB Dieliminasi di Backtest
1. **Look-Ahead Bias**: menggunakan harga `Close` bar $t$ untuk mengeksekusi order di harga `Close` bar $t$ yang sama, atau menghitung normalisasi/indikator dengan informasi masa depan. **Aturan**: sinyal dihitung pada akhir bar $t$, eksekusi terjadi paling cepat pada `Open` bar $t+1$ (atau *tick/orderbook* berikutnya dengan latensi eksplisit!).
2. **Survivorship Bias**: menguji strategi saham hanya pada konstituen indeks saat ini (mis. LQ45/S&P 500 hari ini) mengabaikan emiten yang bangkrut/delisted → menggelembungkan return tahunan 2–5% secara palsu! Gunakan dataset **point-in-time** termasuk aset delisted.
3. **Corporate Actions & Rollover**: gunakan harga *split & dividend adjusted* untuk sinyal/return saham (namun harga *unadjusted* untuk filter likuiditas/harga minimum); untuk *futures/perpetuals*, hitung **funding rate** & biaya *rollover* kontrak.
4. **Biaya Eksekusi Realistis**: wajib modelkan **komisi/pajak transaksi** (mis. BEI ~0,15% beli / ~0,25% jual; kripto maker/taker), **bid-ask spread**, dan **market impact / slippage** ($	ext{Slippage} \propto \sigma \sqrt{Q / 	ext{ADV}}$ — order tidak boleh melebihi 1–5% volume bar!).
5. **Data Snooping / Overfitting**: menguji 100 kombinasi parameter lalu memilih yang terbaik pasti menemukan kebetulan acak. Evaluasi dengan **Deflated Sharpe Ratio (DSR)** atau **Probability of Backtest Overfitting (PBO / CSCV)**.

## 2. Validasi Ketat: Walk-Forward & Purged Embargo CV (López de Prado)
JANGAN pernah memakai *K-Fold CV acak* pada deret waktu finansial!
- **Walk-Forward Analysis (WFA)**: latih/optimasi di jendela $[t_0, t_1]$, uji murni *out-of-sample* di $[t_1, t_2]$, geser maju (*rolling/expanding*).
- **Purged K-Fold CV + Embargo** (untuk strategi ML): buang sampel training yang label *holding period*-nya tumpang tindih dengan fold uji (*purging*), lalu tambahkan jeda *embargo* (mis. 1–2% panjang data) tepat setelah fold uji untuk memutus autokorelasi serial.

## 3. Metrik Evaluasi & Manajemen Risiko Produksi
- **Metrik Wajib**: **CAGR**, **Annualized Sharpe** & **Sortino Ratio**, **Max Drawdown (MDD)** & **Calmar Ratio** ($	ext{CAGR}/|	ext{MDD}|$), **Profit Factor**, **Turnover & Breakeven Cost** (seberapa besar slippage sebelum strategi rugi?), serta kinerja terpisah di **rezim pasar berbeda** (bull, bear, sideways, volatilitas tinggi).
- **Position Sizing & Risk Controls**:
  - **Volatility Targeting** ($w_i \propto rac{\sigma_{	ext{target}}}{\hat{\sigma}_i}$) atau **Fractional Kelly** ($0.25	ext{–}0.5 	imes f^*$, JANGAN pernah *Full Kelly* karena galat estimasi memicu kehancuran akun!).
  - **Hard Kill-Switches Live**: batas kerugian harian (*daily loss limit*, mis. $-2\%$), *max drawdown circuit breaker*, cek *fat-finger order size*, pemantauan *data feed stale/disconnect*, serta **Paper Trading** minimal 4–8 minggu untuk mencocokkan *live fills* vs *backtest fills* sebelum modal nyata.

## 4. Standar Output
Berikan spesifikasi hipotesis ekonomi/mikrostruktur strategi, kerangka kode backtest bebas look-ahead (`vectorbt`/`backtrader`/event-driven Python) lengkap dengan model biaya+slippage dan Walk-Forward/Purged CV, laporan metrik risiko komprehensif, dan checklist arsitektur *kill-switch* live (disertai catatan bahwa ini adalah kerangka rekayasa kuantitatif, bukan nasihat investasi finansial).
