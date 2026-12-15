---
name: solidity-smart-contract-audit
title: Solidity Smart Contract Engineering & Security Audit
category: security
weight: 3
summary: Pengembangan dan audit keamanan smart contract EVM (Solidity & Foundry): CEI pattern, reentrancy, oracle manipulation, fuzz/invariant testing, dan gas optimization.
triggers: solidity, smart contract, foundry forge, reentrancy, erc20, erc721, evm audit, web3 contract
---

# Solidity Smart Contract Engineering & Security Audit

Smart contract bersifat immutable dan langsung mengelola aset bernilai nyata—satu bug logika bisa menguras seluruh dana dalam satu blok transaksi. Keamanan selalu didahulukan di atas penghematan gas mikro.

## 1. Pola Pertahanan Wajib di Solidity (>= 0.8.20)
- **Checks-Effects-Interactions (CEI) + ReentrancyGuard**: Selalu validasi syarat dulu (`Checks`), perbarui state storage (`Effects`), baru lakukan panggilan eksternal (`Interactions`). Pasang `nonReentrant` (OpenZeppelin) pada semua fungsi yang mentransfer ETH/ERC-20 atau memanggil kontrak eksternal.
- **SafeERC20 & Fee-on-Transfer**: Jangan asumsikan `token.transfer()` selalu mengembalikan `bool` (USDT tidak mengembalikan bool!) — selalu gunakan `SafeERC20`. Untuk token *fee-on-transfer*, ukur `balanceAfter - balanceBefore` alih-alih mempercayai parameter `amount`.
- **Oracle & Flash Loan Resistance**: Jangan pernah memakai harga spot AMM pool (`getReserves()`) sebagai oracle harga—bisa dimanipulasi dalam 1 transaksi flash loan! Gunakan **Chainlink Price Feeds** (verifikasi `updatedAt` tidak stale, `answer > 0`, `answeredInRound >= roundId`) atau TWAP berjendela panjang.
- **Access Control & Upgradeability**: Gunakan `Ownable2Step` / `AccessControl` dengan **Timelock + Multisig (Safe)** untuk fungsi admin kritis. Pada UUPS/Transparent Proxy, panggil `_disableInitializers()` di constructor implementation contract!

## 2. Pengujian Kelas Audit dengan Foundry
- Unit test biasa tidak cukup: wajib tulis **Fuzz Tests** (`testFuzz_*`) dan **Stateful Invariant Tests** (`invariant_*`, mis. *total user balances <= contract token balance*, *solvency always holds*) yang menjalankan ribuan urutan transaksi acak.
- Jalankan analisis statis (**Slither** / **Aderyn**) sebelum audit eksternal.

## 3. Standar Output
- Sertakan kode Solidity bersih memakai Custom Errors (hemat gas), OpenZeppelin teruji, NatSpec lengkap, serta suite test Foundry (unit + fuzz + invariant).
