<div align="center">

# 🧠 Agent Skills

**502 skill siap pakai untuk AI Agent — dari coding, bisnis, data, desain, sampai kehidupan sehari-hari.**

Kumpulan "otak tambahan" terkurasi yang membuat asisten AI kamu bekerja seperti profesional senior di bidangnya: bukan sekadar menjawab, tapi mengerjakan dengan standar industri.

![Skills](https://img.shields.io/badge/skills-502-8b5cf6) ![Kategori](https://img.shields.io/badge/kategori-13-3b82f6) ![Format](https://img.shields.io/badge/format-Markdown-green) ![Lisensi](https://img.shields.io/badge/lisensi-MIT-yellow) ![Platform](https://img.shields.io/badge/works%20with-Claude%20Code%20%7C%20Cursor%20%7C%20Codex-blueviolet)

</div>

---

## ✨ Apa Ini?

**Agent Skills** adalah pustaka berisi **502 lembar pengetahuan terstruktur** yang bisa dibaca oleh AI agent (Claude, GPT, atau agent lain yang mendukung sistem skill/konteks) agar mengerjakan tugas dengan **metodologi profesional**, bukan jawaban generik.

Setiap skill adalah satu folder berisi `SKILL.md` — ringkasan playbook, prinsip, checklist, dan standar kualitas yang biasanya hanya dikuasai praktisi senior. Bayangkan seperti memberi agent kamu **502 sertifikat keahlian** sekaligus.

> 💡 **Kenapa penting?** AI tanpa konten ahli menghasilkan jawaban rata-rata. AI dengan skill yang tepat menghasilkan pekerjaan selevel profesional — lengkap dengan kasus tepi, jebakan umum, dan standar industri.

---

## 📚 13 Kategori, 502 Skill

| Kategori | Jumlah | Contoh Isi |
|---|---:|---|
| 💻 **Code** | 177 | TypeScript strict, Rust async, Flutter, Three.js/WebGL, GraphQL, Docker, SvelteKit, Godot/Unity |
| 💼 **Business** | 80 | Unit economics F&B, fundraising & term sheet, GTM playbook, Google Ads, franchise STPW |
| 🌐 **General** | 37 | Git workflow, debugging protocol, spreadsheet, tutor belajar, kesiapsiagaan bencana |
| 📊 **Data** | 34 | dbt & data warehouse, DuckDB/Polars, causal inference, time-series forecasting, vector DB |
| 🎨 **Design** | 33 | UI anti-"AI slop", design system, dark mode OKLCH, Figma plugin API, tipografi web |
| 🤖 **AI** | 33 | RAG lanjutan (HyDE), tool calling & guardrails, LoRA fine-tuning, ZK-proof, LLM serving (vLLM) |
| ✍️ **Writing** | 32 | Skripsi & PRISMA, copywriting ID, skenario film, esai LPDP/Chevening, skrip YouTube |
| ⚙️ **Ops** | 30 | Kubernetes hardening, Vault, SRE & chaos engineering, GitOps ArgoCD, FinOps |
| 🎬 **Media** | 18 | Produksi podcast, color grading DaVinci, sound design foley, video editing pacing |
| 🔐 **Security** | 15 | OWASP ASVS, Zero Trust IAM, container hardening, SIEM Wazuh, supply chain SBOM |
| 🏢 **Office** | 7 | Word/docx profesional, Excel & model keuangan, presentasi |
| 🎓 **Education** | 4 | Teknik belajar (Anki & Feynman), kurikulum & instructional design |
| 🕹️ **Agent** | 2 | Perencanaan tugas agentic, penyelesaian tugas panjang sampai tuntas |

---

## 🗂️ Struktur Repo

```text
Agent-Skills/
├── README.md
├── LICENSE
├── install.sh               # Installer otomatis (lihat tutorial di bawah)
└── <nama-skill>/            # 502 folder, satu per skill
    └── SKILL.md             # Isi playbook skill
```

Setiap `SKILL.md` ditulis ringkas (1–4 KB) agar hemat konteks, tetapi padat dan langsung bisa dipraktikkan.

---

## 🛠️ Tutorial Pemasangan

Ada **dua cara**: otomatis lewat `install.sh` (disarankan, menambahkan frontmatter agar skill terdeteksi), atau manual.

### ⚡ Cara 1: Installer Otomatis (Disarankan)

```bash
git clone https://github.com/XYCoolcraft/Agent-Skills.git
cd Agent-Skills
chmod +x install.sh

./install.sh                 # menu interaktif — pilih harness
./install.sh claude          # Claude Code, semua proyek di komputer ini
./install.sh claude-project  # Claude Code, hanya repo/proyek ini
./install.sh agents          # Cursor, Codex, dan agent lain (global)
./install.sh all             # pasang ke semua lokasi
./install.sh uninstall       # cabut semua skill yang dipasang
```

Installer akan otomatis:
1. **Menambahkan YAML frontmatter** (`name` + `description`) ke setiap `SKILL.md` — ini **wajib** agar harness mengenali skill, karena file asli di repo tidak menyertakannya.
2. Menyalin hasilnya ke folder skill harness yang kamu pilih.
3. Menampilkan jumlah skill yang berhasil dipasang.

> ⚠️ Jangan memasang 502 skill sekaligus jika harness-mu bingung dengan terlalu banyak pilihan — pertimbangkan menyalin hanya folder skill yang kamu butuhkan (lihat cara manual di bawah).

### 🤖 Cara 2: Claude Code

Skill Claude Code hidup di dua lokasi:

| Scope | Path | Berlaku untuk |
|---|---|---|
| Personal | `~/.claude/skills/<nama>/SKILL.md` | Semua proyek di komputermu |
| Proyek | `.claude/skills/<nama>/SKILL.md` | Repo ini saja (ter-commit, ikut rekan tim) |

```bash
# Opsi A — semua skill sekaligus:
./install.sh claude

# Opsi B — hanya skill tertentu (contoh: git & debugging):
mkdir -p ~/.claude/skills
cp -r git-workflow ~/.claude/skills/
cp -r debugging-protocol ~/.claude/skills/
```

Lalu verifikasi di dalam Claude Code: ketik **`/skills`** untuk melihat daftar skill yang terdeteksi, atau panggil langsung dengan **`/<nama-skill>`**.

> 💡 Karena file asli belum ber-frontmatter, cara manual butuh langkah tambahan: tambahkan blok ini di baris paling atas setiap `SKILL.md` yang disalin:
>
> ```yaml
> ---
> name: git-workflow
> description: Git Workflow & Kolaborasi Kode yang Aman. Gunakan saat branching, commit, rebase, atau memulihkan kesalahan git.
> ---
> ```
>
> Atau biarkan `install.sh` yang melakukannya otomatis. 😉

### 🎯 Cara 3: Cursor, Codex, Grok Build & Agent Lain

| Agent | Folder proyek | Folder personal |
|---|---|---|
| Cursor | `.agents/skills/` atau `.cursor/skills/` | `~/.agents/skills/` atau `~/.cursor/skills/` |
| OpenAI Codex | `.agents/skills/` | `~/.agents/skills/` |
| Grok Build | `.grok/skills/` | `~/.grok/skills/` |

```bash
./install.sh agents   # pasang ke ~/.agents/skills (dibaca Cursor & Codex)
./install.sh cursor   # pasang ke ~/.cursor/skills
./install.sh grok     # pasang ke ~/.grok/skills
```

### 📦 Cara 4: Aplikasi Agentic Buatan Sendiri (auto-loading)

Buat loader sederhana yang memindai folder dan memuat skill berdasarkan kata kunci tugas:

```python
import pathlib
skills = {d.name: (d / "SKILL.md").read_text()
          for d in pathlib.Path("Agent-Skills").iterdir()
          if d.is_dir() and (d / "SKILL.md").exists()}
# pilih skill yang relevan → masukkan ke system prompt / konteks agent
```

### 🧑‍🎓 Cara 5: Tanpa Agent (Belajar Manual)

Tidak punya agent? Tetap berguna sebagai **cheat sheet & playbook pribadi** — buka folder yang kamu butuhkan dan baca langsung. Cari topik tertentu dengan:

```bash
grep -ril "docker" */SKILL.md
```

---

## 🚀 Mulai Cepat

```bash
# 1. Clone
git clone https://github.com/XYCoolcraft/Agent-Skills.git
cd Agent-Skills

# 2. Jelajahi
ls                                        # lihat 502 folder skill
cat system-design-architecture/SKILL.md   # baca salah satu skill

# 3. Pasang ke harness-mu
./install.sh claude
```

> 🤖 **Prompt siap pakai (tanpa install):** *"Sebelum mengerjakan tugas ini, baca `technical-writing/SKILL.md` di repo ini dan ikuti standarnya."*

---

## 🎯 Untuk Apa Saja?

- 🧑‍💻 **Developer** — membangun API, game, app mobile, infrastruktur cloud dengan best practice
- 💼 **Founder & UMKM** — hitung HPP, unit economics, pajak UMKM Indonesia, perizinan NIB/BPOM
- 📈 **Marketer** — SEO teknis, email lifecycle, KOL & affiliate ops, WhatsApp Business API
- 🎓 **Mahasiswa & Peneliti** — skripsi, tinjauan pustaka PRISMA, persiapan sidang, esai beasiswa
- 🎨 **Kreator** — desain UI, motion graphic, sound design, penulisan naskah
- 📊 **Data Scientist** — eksperimen A/B yang valid, ML tabular, data quality, forecasting
- 🔐 **Security Engineer** — audit defensif, threat modeling, passkeys, SSO enterprise

---

## ❓ Pemecahan Masalah

| Masalah | Solusi |
|---|---|
| Skill tidak muncul di Claude Code (`/skills` kosong) | Pastikan frontmatter `name:` & `description:` ada di baris atas `SKILL.md` — jalankan `./install.sh` agar ditambahkan otomatis |
| Skill terpasang tapi tidak pernah dipakai agent | Perkuat kalimat `description:` agar menjelaskan *kapan* skill dipakai, bukan hanya judulnya |
| Terlalu banyak skill membingungkan agent | Pasang selektif: salin hanya folder yang relevan dengan pekerjaanmu |
| Ingin mencabut semuanya | `./install.sh uninstall` |

---

## 🤝 Kontribusi

Kontribusi terbuka! Silakan buat issue atau pull request jika ingin:
- ➕ Menambah skill baru (buat folder `<nama-skill>/SKILL.md`, ikuti format & gaya yang ada)
- 🔧 Memperbaiki/memutakhirkan skill yang sudah ada
- 🌍 Menerjemahkan skill ke bahasa lain

---

## 📄 Lisensi

Dirilis di bawah lisensi [MIT](LICENSE) — bebas dipakai, dimodifikasi, dan didistribusikan, termasuk untuk proyek komersial.

---

<div align="center">

**⭐ Beri star kalau bermanfaat — dan bagikan ke sesama builder!**

Made with 🧠 by [XYCoolcraft](https://github.com/XYCoolcraft)

</div>