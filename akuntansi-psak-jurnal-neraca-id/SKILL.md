---
name: akuntansi-psak-jurnal-neraca-id
title: Akuntansi PSAK, Jurnal Umum & Laporan Keuangan Indonesia
category: business
weight: 3
summary: Playbook akuntansi berbasis PSAK/SAK EMKM Indonesia: bagan akun (CoA), jurnal umum & penyesuaian, neraca lajur, laporan laba rugi, posisi keuangan, dan arus kas.
triggers: akuntansi psak, sak emkm, jurnal umum, neraca saldo, laporan laba rugi, arus kas, buku besar, chart of accounts
---

# Akuntansi PSAK, Jurnal Umum & Laporan Keuangan Indonesia

Gunakan playbook ini untuk menyusun pembukuan yang tertib, konsisten, dan siap diaudit bagi UMKM maupun korporasi di Indonesia sesuai kerangka **SAK EMKM** (entitas mikro/kecil/menengah), **SAK Entitas Privat (SAK EP)**, atau **PSAK Umum** (berbasis IFRS).

## 1. Pemilihan Standar & Struktur Bagan Akun (Chart of Accounts)
Pastikan entitas menggunakan standar yang tepat sebelum membuat jurnal:
- **SAK EMKM**: Fokus pada biaya historis (*historical cost*); laporan minimum terdiri dari Laporan Posisi Keuangan, Laporan Laba Rugi, dan Catatan atas Laporan Keuangan (CaLK).
- **SAK EP / PSAK Umum**: Wajib untuk entitas dengan akuntabilitas publik, kredit bank besar, atau investor institusional; mencakup Laporan Perubahan Ekuitas, Laporan Arus Kas, pengakuan sewa (PSAK 116/73), dan pendapatan kontrak (PSAK 115/72).

| Kode Akun | Kelompok Akun | Saldo Normal | Contoh Sub-Akun Praktis |
| :--- | :--- | :--- | :--- |
| `1-1xxx` | Aset Lancar | Debit | Kas, Bank Operasional, Piutang Usaha, Persediaan, PPN Masukan, Biaya Dibayar Dimuka |
| `1-2xxx` | Aset Tidak Lancar | Debit | Peralatan, Kendaraan, Bangunan, Akumulasi Penyusutan (Kredit) |
| `2-1xxx` | Liabilitas Jangka Pendek | Kredit | Utang Usaha, Utang PPh 21/23/Final, PPN Keluaran, Pendapatan Diterima Dimuka |
| `2-2xxx` | Liabilitas Jangka Panjang | Kredit | Utang Bank > 12 Bulan, Liabilitas Sewa, Liabilitas Imbalan Kerja |
| `3-xxxx` | Ekuitas | Kredit | Modal Disetor, Prive/Dividen (Debit), Saldo Laba Ditahan, Laba Tahun Berjalan |
| `4-xxxx` | Pendapatan | Kredit | Penjualan Produk/Jasa, Retur & Potongan Penjualan (Debit) |
| `5-xxxx` | Beban Pokok Penjualan (HPP) | Debit | Bahan Baku, Tenaga Kerja Langsung, Overhead Pabrik, Ongkir Pembelian |
| `6-xxxx` | Beban Operasional | Debit | Gaji & Tunjangan, Sewa, Listrik/Internet, Pemasaran, Penyusutan |
| `7-xxxx` | Pendapatan/Beban Lain-lain | Kredit/Debit | Pendapatan Bunga Bank, Beban Administrasi Bank, Selisih Kurs, Beban Bunga |

## 2. Siklus Akuntansi & Rumus Penyesuaian Inti
Terapkan prinsip **basis akrual** (*accrual basis*) agar pendapatan dan beban diakui pada periode terjadinya (*matching principle*):
- **Persamaan Dasar**: `Aset = Liabilitas + Ekuitas + (Pendapatan - Beban)`.
- **Penyusutan Garis Lurus**: `Beban Penyusutan/Bulan = (Harga Perolehan - Nilai Residu) / (Masa Manfaat Tahun × 12)`. Pastikan rekonsiliasi antara masa manfaat komersial (PSAK) vs fiskal (Kelompok 1–4 UU PPh) dicatat sebagai beda temporer.
- **Harga Pokok Penjualan (Sistem Periodik)**: `HPP = Persediaan Awal + Pembelian Bersih - Persediaan Akhir`. Pada sistem perpetual, jurnal HPP dicatat setiap kali transaksi penjualan terjadi (`Dr HPP / Cr Persediaan`).
- **Pendapatan Diterima Dimuka (Deferred Revenue)**: Pembayaran dimuka (misalnya langganan 12 bulan Rp12 juta) **tidak boleh** langsung diakui seluruhnya sebagai pendapatan. Catat `Dr Bank Rp12jt / Cr Pendapatan Diterima Dimuka Rp12jt`, lalu amortisasi tiap bulan Rp1jt (`Dr Pendapatan Diterima Dimuka / Cr Pendapatan`).

## 3. Checklist Tutup Buku Bulanan (Month-End Closing)
1. **Rekonsiliasi Bank**: Cocokkan saldo buku besar bank dengan rekening koran; catat *outstanding checks*, *deposit in transit*, biaya admin, dan jasa giro.
2. **Cut-Off & Akrual**: Pastikan seluruh tagihan listrik, gaji, komisi, dan faktur vendor bulan berjalan sudah diakru (`Dr Beban / Cr Beban Masih Harus Dibayar`).
3. **Stock Opname & Aging**: Bandingkan kartu stok fisik vs sistem; tinjau *Aging Piutang* (> 90 hari pertimbangkan penyisihan piutang tak tertagih).
4. **Rekonsiliasi Pajak**: Samakan saldo `PPN Keluaran - PPN Masukan` dengan SPT Masa PPN dan periksa pemotongan PPh 21/23/4(2).
5. **Jurnal Penutup (Akhir Tahun)**: Tutup akun nominal (Pendapatan & Beban) ke Ikhtisar Laba Rugi lalu pindahkan ke Saldo Laba Ditahan.

## 4. Kesalahan Fatal yang Sering Terjadi
- Mencampur transaksi pribadi pemilik ke akun beban operasional (seharusnya dicatat sebagai **Prive** pada CV/Perorangan atau **Piutang Pemegang Saham/Dividen** pada PT).
- Mengakui pembelian aset tetap (laptop, mesin) sebagai beban langsung sehingga laba rugi terdistorsi dan aset hilang dari daftar inventaris.
- Mengakui PPN yang dipungut dari pelanggan sebagai bagian dari omzet penjualan (PPN Keluaran adalah **liabilitas**, bukan pendapatan).

## 5. Standar Output
- Sajikan entri jurnal dalam tabel terstruktur (`Tanggal | Kode & Nama Akun | Debit | Kredit | Keterangan`) dengan total Debit **selalu sama persis** dengan Kredit.
- Sertakan dampak transaksi ke 3 laporan utama (Laba Rugi, Neraca, Arus Kas) serta catatan koreksi fiskal jika relevan dengan perpajakan Indonesia.
