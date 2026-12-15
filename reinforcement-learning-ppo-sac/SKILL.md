---
name: reinforcement-learning-ppo-sac
title: Reinforcement Learning: Gymnasium, PPO, SAC & Reward Shaping
category: ai
weight: 3
summary: Desain environment & pelatihan agen RL yang stabil: kontrak Gymnasium, pemilihan PPO/SAC/DQN, reward shaping bebas reward hacking, vector environments, dan evaluasi multi-seed.
triggers: reinforcement learning, ppo, sac, gymnasium, reward shaping, stable baselines3, cleanrl, rl agent, policy gradient
---

# Reinforcement Learning: Gymnasium, PPO, SAC & Reward Shaping

Reinforcement Learning sangat sensitif terhadap bug halus: satu kesalahan tanda pada *termination vs truncation*, skala observasi tak ternormalisasi, atau celah *reward hacking* dapat membuat agen terlihat "konvergen" dengan reward tinggi padahal perilakunya sama sekali tidak menyelesaikan tugas dunia nyata.

## 1. Memilih Algoritma yang Tepat
- **PPO (Proximal Policy Optimization — On-Policy)**: pilihan default paling stabil untuk aksi diskrit maupun kontinu apabila simulator cepat (bisa menjalankan 16–4096 *vectorized environments* paralel di CPU/GPU via `SyncVectorEnv`/`IsaacLab`/`Brax`). Objektif clipped surrogate:
  $$L^{	ext{CLIP}}(	heta) = \hat{\mathbb{E}}_t\left[\min\left(r_t(	heta)\hat{A}_t,\; 	ext{clip}(r_t(	heta), 1-\epsilon, 1+\epsilon)\hat{A}_tight)ight]$$
- **SAC (Soft Actor-Critic — Off-Policy)**: pilihan utama untuk **ruang aksi kontinu** (*robotics, control, energy dispatch*) saat *sample efficiency* mahal; memaksimalkan reward + entropi kebijakan ($lpha \mathcal{H}(\pi)$) dengan *twin Q-networks* untuk meredam *overestimation bias*.
- **Rainbow DQN / QR-DQN**: khusus ruang aksi diskrit kecil saat *sample efficiency* sangat kritis.
- **Offline RL (CQL / IQL / Decision Transformer)**: jika eksplorasi online berbahaya/mahal dan hanya tersedia log historis; wajib menahan kebijakan agar tidak keluar dari distribusi data (*out-of-distribution action extrapolation*).

## 2. Kontrak Environment Gymnasium & Bug Paling Mematikan
- **Terminated vs Truncated (KRITIS!)**:
  - `terminated = True`: episode berakhir secara alami (gagal/jatuh/tujuan tercapai) → nilai bootstrap $V(s_{t+1}) = 0$.
  - `truncated = True`: episode dipotong batas waktu (*time limit*) → **WAJIB bootstrap** $V(s_{t+1})$! Memperlakukan *time limit* sebagai `terminated` membuat agen takut mendekati batas waktu dan merusak fungsi nilai.
- **Normalisasi & Ruang Aksi**: skala seluruh observasi ke rentang $[-1, 1]$ atau gunakan `VecNormalize` (running mean/std — **bekukan statistiknya saat evaluasi!**). Definisikan ruang aksi kontinu simetris `Box(-1, 1)` lalu petakan ke satuan fisik di dalam `step()`.

## 3. Reward Shaping Bebas Reward Hacking
- **Potential-Based Reward Shaping (Ng et al.)**: satu-satunya bentuk *dense reward* yang secara matematis dijamin tidak mengubah kebijakan optimal:
  $$R'(s, a, s') = R(s, a, s') + \gamma \Phi(s') - \Phi(s)$$
- **Waspadai Reward Hacking**: jika memberi bonus `+0.1` tiap langkah "bergerak maju" tanpa syarat selesai, agen akan berputar-putar kecil untuk memanen bonus tak terbatas. Selalu uji agen dengan memutar video rollout dan cek metrik sukses bisnis/fisik yang terpisah dari *shaped reward*.

## 4. Protokol Debugging & Evaluasi Ketat (CleanRL / SB3)
1. **Sanity Check Awal**: jalankan `gymnasium.utils.env_checker.check_env(env)` dan uji agen acak (*random policy*) + heuristik sederhana sebagai baseline sebelum menyentuh deep RL.
2. **Kurva Diagnostik Wajib di TensorBoard/W&B**:
   - `explained_variance` critic (harus naik mendekati `0.7–0.95`; jika $\le 0$, critic gagal belajar!).
   - `approx_kl` (untuk PPO idealnya `0.005–0.02`; jika meledak, turunkan LR atau aktifkan `target_kl`).
   - `policy_entropy` (turun terlalu cepat ke 0 = eksplorasi mati prematur).
3. **Evaluasi Multi-Seed**: JANGAN pernah mengambil kesimpulan dari 1 seed! Laporkan rata-rata + *Interquartile Mean (IQM)* dan 95% CI dari minimal **5 random seeds** pada environment evaluasi deterministik terpisah.

## 5. Standar Output
Berikan desain MDP lengkap (State space, Action space, Reward function + Potential shaping, Termination vs Truncation), kerangka kelas `gymnasium.Env`, skrip training PPO/SAC (CleanRL atau Stable-Baselines3) dengan `VecNormalize` dan evaluasi deterministik, serta daftar metrik diagnostik.
