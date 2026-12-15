---
name: bioinformatics-genomics-pipelines
title: Bioinformatics, Genomics & Reproducible Pipelines (Nextflow)
category: data
weight: 3
summary: Pipeline bioinformatika modern yang reproducible: QC FASTQ/BAM/VCF, Nextflow/Snakemake dengan container, RNA-seq DESeq2, dan integritas versi genom referensi.
triggers: bioinformatika, bioinformatics, nextflow, snakemake, fastq bam vcf, rna-seq, deseq2, genomics pipeline
---

# Bioinformatics, Genomics & Reproducible Pipelines (Nextflow)

Analisis genomik yang tidak mengunci versi *reference genome*, versi alat, dan parameter container tidak dapat direproduksi 6 bulan kemudian—dan mencampur build genom (GRCh37/hg19 vs GRCh38/hg38) merusak seluruh koordinat varian.

## 1. Reproducibility & Manajemen Workflow
- Bangun pipeline menggunakan **Nextflow (DSL2 / nf-core standards)** atau **Snakemake** dengan setiap proses dikemas dalam **Docker / Singularity (Apptainer)** atau **Conda/Bioconda** berversi eksak (pin tag versi, bukan `:latest`).
- Selalu dokumentasikan versi persis **Reference Genome** (FASTA + indeks + GTF/GFF annotation dari Ensembl/GENCODE/RefSeq) dan checksum SHA256 file mentah (FASTQ).

## 2. Quality Control (QC) Wajib di Setiap Tahap
- **Raw Reads (FASTQ)**: Jalankan `FastQC` + `fastp` / `Trimmomatic` (cek kualitas Phred per-base, konten adapter, GC bias, duplikasi) dan gabungkan laporan seluruh sampel dengan **`MultiQC`**.
- **Alignment (BAM/CRAM)**: Verifikasi mapping rate, properly paired reads, coverage depth (`samtools flagstat`, `mosdepth`), dan tandai duplikat PCR bila relevan (penting untuk WGS/WES; hati-hati pada RNA-seq!).
- **RNA-seq Differential Expression**: Gunakan **raw integer counts** (dari `featureCounts`, `STAR --quantMode`, atau `Salmon`/`tximport`) sebagai input ke **DESeq2 / edgeR**—**JANGAN** pernah memasukkan TPM/FPKM/RPKM yang sudah dinormalisasi ke DESeq2! Sertakan faktor *batch* dalam formula desain (`~ batch + condition`) dan kontrol FDR (*Benjamini-Hochberg padj < 0.05* + log2FC threshold).

## 3. Standar Output
- Sertakan skrip Nextflow DSL2 / Snakemake / R (DESeq2) yang modular, langkah QC MultiQC, serta pemeriksaan batch effect (PCA plot sebelum interpretasi biologis).
