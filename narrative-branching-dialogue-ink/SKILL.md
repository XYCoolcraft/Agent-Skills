---
name: narrative-branching-dialogue-ink
title: Interactive Narrative & Branching Dialogue Design (Ink/Twine)
category: writing
weight: 3
summary: Merancang cerita interaktif dan dialog bercabang untuk game (Ink/Twine): struktur Branch-and-Bottleneck, state variables, pilihan bermakna, dan bark systems.
triggers: branching dialogue, narasi game, ink narrative, twine story, cerita bercabang, dialogue tree
---

# Interactive Narrative & Branching Dialogue Design (Ink/Twine)

Kesalahan terbesar penulis narasi interaktif adalah membuat pohon cabang murni (*exponential branching*): 2 pilihan per adegan selama 10 adegan menghasilkan $2^{10} = 1.024$ akhir yang mustahil ditulis dan diuji. Desain narasi game profesional menciptakan **ilusi agensi yang mendalam sekaligus konsekuensi nyata** lewat arsitektur cabang yang terkendali.

## 1. Arsitektur Percabangan (Branching Topologies)
- **Branch-and-Bottleneck (Standar Emas RPG)**: pemain bercabang ke beberapa pendekatan/konsekuensi lokal, lalu menyatu kembali di titik simpul utama (*bottleneck*) dengan **state/memori yang berbeda** (karakter mengingat pilihan Anda, relasi berubah, item terbawa).
- **Gauntlet / Hub-and-Spoke**: satu pusat eksplorasi (*hub*) dengan beberapa misi/topik yang bisa dipilih dalam urutan bebas (*spoke*), sambil memperbarui kondisi dunia di *hub*.
- **Storylets / Quality-Based Narrative (QBN)**: potongan adegan modular yang muncul dinamis saat kondisi variabel tertentu terpenuhi (mis. `kepercayaan_raja >= 3 && malam_hari == true`).

## 2. Merancang Pilihan yang Bermakna (Meaningful Choices)
Hindari pilihan palsu (*"Ya"* vs *"Ya, tapi dengan nada sarkas"* yang hasilnya 100% identik) maupun pilihan hitam-putih klise (*"Selamatkan anak kucing"* vs *"Bakar desa"*):
- **Signaling & Foreshadowing**: pemain harus bisa menalar *mengapa* pilihan A berbeda dari B (beri konteks moral, taktis, atau relasional), tanpa membocorkan seluruh akibatnya.
- **4 Tipe Pilihan Kuat**:
  1. *Roleplay / Ekspresi Karakter* (membentuk kepribadian & respons emosional NPC).
  2. *Taktis / Resource Trade-off* (aman tapi mahal vs cepat tapi berisiko).
  3. *Dilema Nilai* (dua nilai baik yang saling bertabrakan—mis. kesetiaan vs keadilan).
  4. *Delayed Consequence* (dampak baru terasa 2 bab kemudian sehingga dunia terasa bereaksi).

## 3. Implementasi Teknis di Ink / Twine & Bark Systems
- **Tracking State yang Rapi**: gunakan sedikit variabel bernilai tinggi (*Reputation, Trust, World Flags, Tone*) ketimbang ratusan *boolean* sekali pakai.
  ```ink
  VAR trust_sari = 0
  === gerbang_kota ===
  Sari menatap surat segel di tanganmu. "Kau yakin ini asli?"
  * [Tunjukkan cap lilinnya tanpa ragu]
      ~ trust_sari += 1
      -> lolos_pemeriksaan
  * [Sembunyikan dan tawarkan suap]
      ~ trust_sari -= 2
      -> curiga_penjaga
  ```
- **Barks & Ambient Dialogue**: tulis dialog pendek 1 baris (*barks*) saat eksplorasi atau tempur (maksimal 8–12 kata agar terbaca cepat di atas kepala karakter) dengan variasi minimal 3–5 baris per kondisi dan *cooldown* agar tidak repetitif.
- **Aturan Panjang UI Dialog**: batasi setiap kotak dialog maksimal **2–3 baris (~25–35 kata)**; pecah monolog panjang dengan aksi atau reaksi lawan bicara.

## 4. Standar Output
- Sajikan **Narrative Architecture Map (Mermaid)**, **State & Variable Ledger**, **Script Dialog Bercabang siap jalan dalam format Ink/Twine/Tabel Lokalisasi**, serta **Playtest Matrix** untuk memastikan tidak ada *dead-end*, *soft-lock*, atau kontradiksi kontinuitas.
