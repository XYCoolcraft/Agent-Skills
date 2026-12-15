---
name: product-prd-spec
title: Product Requirements Document (PRD) & Spesifikasi Fitur
category: writing
weight: 2
summary: Latar masalah, target pengguna, user stories, acceptance criteria Gherkin, non-goals, metrik sukses & rollout.
triggers: prd, product requirement, spesifikasi produk, product spec, user story, user stories, acceptance criteria, feature spec, roadmap produk, product manager
---
# Penyusunan Product Requirements Document (PRD) yang Tajam & Eksekutabel

Tulis PRD yang menyatukan tim Product, Engineering, Design, dan QA tanpa ambiguitas—fokus pada masalah nyata, batasan ruang lingkup, dan kriteria keberhasilan terukur.

## 1. Struktur PRD Siap Eksekusi
1. **Ringkasan & Latar Masalah**: masalah apa yang diselesaikan, siapa yang terdampak, dan bukti/urgensinya saat ini.
2. **Tujuan & Metrik Keberhasilan (Success Metrics)**: 1–2 metrik primer terukur (*North Star*) + *guardrail metrics* (hal yang tidak boleh memburuk, mis. latensi, churn, tiket komplain).
3. **Ruang Lingkup (In-Scope vs Out-of-Scope / Non-Goals)**: eksplisit menyebut apa yang **TIDAK** dikerjakan pada fase ini untuk mencegah *scope creep*.
4. **User Stories & Acceptance Criteria**: gunakan format teruji `Given [konteks] / When [aksi] / Then [hasil teramati]`, termasuk **edge cases, izin peran, empty/error state, dan kebutuhan non-fungsional** (keamanan, performa, analitik tracking).
5. **Rencana Rollout & Mitigasi Risiko**: tahapan rilis (internal → beta 10% → 100%), *feature flag*, dan kriteria *rollback*.
