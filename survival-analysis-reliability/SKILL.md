---
name: survival-analysis-reliability
title: Survival Analysis, Time-to-Event & Reliability Engineering
category: data
weight: 3
summary: Analisis waktu-hingga-kejadian dengan data tersensor: Kaplan-Meier, Cox Proportional Hazards, Weibull/AFT reliability, competing risks, dan evaluasi Concordance Index / Brier Score.
triggers: survival analysis, kaplan meier, cox proportional hazards, weibull reliability, censored data, lifelines, mtbf, hazard ratio
---

# Survival Analysis, Time-to-Event & Reliability Engineering

Memprediksi kapan mesin rusak, pelanggan berhenti berlangganan, atau pinjaman gagal bayar dengan regresi biasa (membuang data yang belum mengalami kejadian atau menganggap waktu observasi terakhir sebagai waktu kejadian) menghasilkan **bias estimasi parah** karena mengabaikan **Right-Censoring**.

## 1. Konsep Inti & Penanganan Data Tersensor
Setiap observasi dicatat sebagai pasangan $(T_i, E_i)$: $T_i = \min(T_i^{	ext{event}}, C_i^{	ext{censor}})$ dan indikator kejadian $E_i \in \{0, 1\}$ ($1$ = kejadian diamati, $0$ = tersensor kanan).
- **Survival Function**: $S(t) = P(T > t) = \exp\left(-\int_0^t h(u)\,duight)$.
- **Hazard Function**: $h(t) = \lim_{\Delta t 	o 0} rac{P(t \le T < t+\Delta t \mid T \ge t)}{\Delta t}$ (laju risiko sesaat).
- **Non-Informative Censoring Assumption**: mekanisme sensor harus independen terhadap risiko kejadian (kondisional pada kovariat $X$). Jika pelanggan menghilang justru karena sakit/tidak puas, asumsi ini dilanggar dan butuh *Inverse Probability of Censoring Weighting (IPCW)*.

## 2. Pemilihan Model (`lifelines` / `scikit-survival`)
1. **Kaplan-Meier Estimator & Log-Rank Test**: langkah pertama wajib untuk memvisualisasikan kurva $S(t)$ antar grup (sertakan *confidence band* & tabel *at-risk counts* di bawah sumbu waktu) serta menguji perbedaan kurva.
2. **Cox Proportional Hazards (Semi-Parametrik)**:
   $$h(t \mid X) = h_0(t) \exp(eta^	op X)$$
   - Interpretasi: $\exp(eta_k)$ adalah **Hazard Ratio (HR)** (HR = 1.4 berarti risiko sesaat 40% lebih tinggi).
   - **Uji Asumsi Proportional Hazards (WAJIB!)**: jalankan uji **Schoenfeld Residuals** (`cph.check_assumptions(df)`). Jika dilanggar ($p < 0.05$), gunakan **Stratified Cox**, tambahkan interaksi dengan waktu $X \cdot \log(t)$, atau pindah ke model AFT/RSF.
3. **Parametric Reliability (Weibull AFT)**: standar emas teknik keandalan (*Reliability Engineering*). Parameter bentuk Weibull $k$ (*shape*):
   - $k < 1$: *infant mortality* (laju gagal menurun seiring waktu).
   - $k = 1$: gagal acak konstan (distribusi Eksponensial, $	ext{MTBF} = 1/\lambda$).
   - $k > 1$: *wear-out* / keausan (laju gagal meningkat → cocok untuk *preventive maintenance* terjadwal!).
4. **Machine Learning Survival & Competing Risks**: gunakan **Random Survival Forest** / **Gradient Boosted Survival** (`scikit-survival`) untuk non-linearitas tinggi. Jika ada kejadian saling meniadakan (mis. gagal bayar vs pelunasan dipercepat), JANGAN sensor kejadian pesaing dengan Kaplan-Meier (akan melebih-lebihkan probabilitas); gunakan **Aalen-Johansen (Cumulative Incidence Function)** atau **Fine-Gray Subdistribution Hazard**.

## 3. Evaluasi & Time-Varying Covariates
- **Metrik Wajib**: **Harrell's C-index** (atau **Uno's IPCW C-index** saat tingkat sensor tinggi), **Time-Dependent AUC** $	ext{AUC}(t)$, dan **Integrated Brier Score (IBS)** untuk mengukur kalibrasi kurva $S(t)$.
- **Immortal Time Bias (Perangkap Fatal)**: JANGAN memasukkan variabel yang nilainya baru diketahui setelah $t=0$ (mis. *"apakah pengguna pernah upgrade?"*) sebagai kovariat statis di $t=0$! Gunakan format data **Counting Process `(start, stop, event)`** dengan `CoxTimeVaryingFitter`.

## 4. Standar Output
Berikan definisi jelas `(duration, event)` & aturan censoring, kode Python (`lifelines`/`scikit-survival`) termasuk uji asumsi Schoenfeld/Weibull fit, interpretasi Hazard Ratio / B10-life / median survival time, serta evaluasi C-index & IBS.
