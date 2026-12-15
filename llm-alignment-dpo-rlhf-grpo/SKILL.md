---
name: llm-alignment-dpo-rlhf-grpo
title: LLM Post-Training & Alignment (SFT, DPO, ORPO, GRPO)
category: ai
weight: 3
summary: Fine-tuning & alignment LLM modern: LoRA/QLoRA SFT, Direct Preference Optimization (DPO), SimPO/ORPO, dan Group Relative Policy Optimization (GRPO) berbasis reward terverifikasi.
triggers: dpo, rlhf, grpo, alignment fine tuning, lora qlora, trl sft, preference optimization, post training llm
---

# LLM Post-Training & Alignment (SFT, DPO, ORPO, GRPO)

Fine-tuning bukan hanya soal menurunkan *training loss*. SFT saja sering menghasilkan model yang patuh format tetapi masih mudah berhalusinasi atau bertele-tele; sementara *preference optimization* (DPO/ORPO) dan RL berbasis verifier (GRPO) mengarahkan perilaku model pada batas kualitas tertinggi.

## 1. Memilih Tahap Post-Training yang Tepat
1. **SFT (Supervised Fine-Tuning)**: gunakan pertama kali untuk mengajarkan format, gaya, domain, atau penggunaan tool baru. Pakai **LoRA / QLoRA** (`r=16..64`, `alpha=2*r`, target semua linear layer `q,k,v,o,gate,up,down_proj`) jika data <50K atau VRAM terbatas; pakai Full Fine-Tuning hanya jika data sangat besar dan perubahan distribusi mendalam.
2. **DPO (Direct Preference Optimization)**: mengoptimalkan pasangan `(prompt, chosen, rejected)` tanpa melatih *reward model* terpisah:
   $$\mathcal{L}_{	ext{DPO}}(\pi_	heta; \pi_{	ext{ref}}) = -\mathbb{E}\left[\log \sigma\left(eta \log rac{\pi_	heta(y_w|x)}{\pi_{	ext{ref}}(y_w|x)} - eta \log rac{\pi_	heta(y_l|x)}{\pi_{	ext{ref}}(y_l|x)}ight)ight]$$
   Parameter kunci: $eta \in [0.05, 0.2]$ (lebih kecil = menyimpang lebih agresif dari referensi), learning rate sangat rendah (`5e-7` s.d. `5e-6` untuk full, `1e-5` s.d. `5e-5` untuk LoRA), 1–2 epoch saja.
3. **ORPO / SimPO**: alternatif lebih hemat memori (tidak perlu memuat *reference model* $\pi_{	ext{ref}}$ di VRAM) dan menambahkan normalisasi panjang (*length normalization*) agar model tidak otomatis bias menghasilkan jawaban lebih panjang.
4. **GRPO (Group Relative Policy Optimization / RLVR)**: unggul untuk tugas ber-verifier objektif (matematika, kode, SQL, format ketat). Untuk tiap prompt $x$, sampel grup $G$ respons $\{o_1, \dots, o_G\}$, hitung reward $r_i$ dari verifier, lalu hitung advantage relatif grup tanpa *critic network*:
   $$A_i = rac{r_i - 	ext{mean}(\{r_1, \dots, r_G\})}{	ext{std}(\{r_1, \dots, r_G\}) + \epsilon}$$

## 2. Konfigurasi Praktis (`trl` / Unsloth / Axolotl)
- **Completion-Only Loss Masking di SFT**: pastikan token `system` dan `user` di-mask (`labels = -100`) sehingga gradien hanya dihitung pada respons `assistant`.
- **Packing & FlashAttention-2**: aktifkan *sequence packing* dengan *block-diagonal attention mask* agar tidak terjadi *cross-document attention leakage*.
- **Kualitas Data Preferensi DPO**: pasangan `chosen` vs `rejected` paling efektif jika `rejected` adalah **on-policy** (dihasilkan oleh model SFT sendiri lalu dikoreksi), bukan pasangan acak yang terlalu mudah dibedakan.

## 3. Failure Modes & Diagnostik Training
1. **Reward Hacking / Length Exploitation**: model memperpanjang jawaban agar tampak meyakinkan. Pantau metrik `rewards/margins`, `rewards/accuracies`, dan `avg_response_length` di W&B; terapkan penalti panjang atau SimPO.
2. **KL Divergence Meledak & Gibberish**: pada DPO/GRPO, jika KL terhadap $\pi_{	ext{ref}}$ naik tajam dan *chosen log-prob* ikut turun bersama *rejected*, turunkan LR 3–5× dan naikkan $eta$.
3. **Catastrophic Forgetting**: evaluasi tidak hanya pada metrik tugas target, tetapi juga *general capability guardrail* (MT-Bench / IFEval / coding sanity check).
4. **Chat Template Mismatch saat Inference**: simpan `tokenizer` & `chat_template` persis sama antara SFT/DPO dan vLLM serving (perhatikan token `eos_token` vs `pad_token` — jangan biarkan `pad_token == eos_token` tanpa masking yang tepat!).

## 4. Standar Output
Berikan rekomendasi metode (SFT/DPO/GRPO) beserta alasannya, format dataset JSONL yang tepat, konfigurasi hyperparameter lengkap (`TRL` / `Axolotl` / `Unsloth`), metrik kurva yang harus dipantau, dan protokol evaluasi sebelum merge adapter.
