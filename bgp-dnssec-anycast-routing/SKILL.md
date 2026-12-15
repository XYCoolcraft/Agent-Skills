---
name: bgp-dnssec-anycast-routing
title: BGP Routing, DNSSEC & Anycast Network Architecture
category: ops
weight: 3
summary: Arsitektur jaringan internet-scale: BGP peering/RPKI/AS-Path, DNSSEC signing & DS record rollover, dan Geo-Anycast routing untuk HA dan mitigasi DDoS.
triggers: bgp, dnssec, anycast, rpki, frr bgp, bird bgp, as path, dns rollover, bgp hijacking
---

# BGP Routing, DNSSEC & Anycast Network Architecture

Pada skala infrastruktur multi-region, hybrid cloud (AWS Direct Connect / GCP Interconnect), atau ISP/CDN, stabilitas global bertumpu pada tiga pilar: **BGP** (routing antar-Autonomous System), **DNSSEC** (integritas resolusi DNS), dan **Anycast** (distribusi trafik ke PoP terdekat).

## 1. BGP Routing & Keamanan (RPKI, MANRS)
- **eBGP vs iBGP**: Gunakan eBGP antar-AS (mis. data center ke cloud atau upstream ISP) dengan `BFD (Bidirectional Forwarding Detection)` agar deteksi link putus turun dari 90–180 detik (default hold timer) menjadi **< 1 detik**.
- **Prefix Filtering & RPKI ROA**: Jangan pernah menerima full routing table tanpa `maximum-prefix` limit (mencegah OOM router akibat route leak!). Terbitkan **RPKI ROA (Route Origin Authorization)** di RIR (APNIC/IDNIC) dan aktifkan **ROV (Route Origin Validation)** di router (FRR/BIRD) untuk membuang prefix `Invalid` (mencegah BGP hijacking).
- **Traffic Engineering**: Kendalikan trafik keluar memakai `Local Preference` (lebih tinggi lebih dipilih) dan pengaruhi trafik masuk memakai `AS-Path Prepending` (secukupnya, 1–3x) atau BGP Communities dari upstream.

```bash
# Verifikasi status sesi BGP & prefix diterima pada FRRouting (FRR)
vtysh -c "show bgp summary"
vtysh -c "show bgp ipv4 unicast neighbors 198.51.100.1 advertised-routes"
vtysh -c "show rpki prefix-table"
```

## 2. DNSSEC: Signing, Validasi & Safe Key Rollover
DNSSEC mencegah *DNS cache poisoning* dengan menandatangani DNS RRset secara kriptografis membentuk rantai kepercayaan dari Root (`.`) -> TLD (`.id`/`.com`) -> Domain Anda.
- **Algoritma Modern**: Gunakan **ECDSA P-256 (`Algorithm 13 / ECDSAP256SHA256`)** atau **Ed25519 (`Algorithm 15`)** — ukuran signature jauh lebih kecil dibanding RSA-2048 sehingga menghindari fragmentasi UDP DNS.
- **NSEC3 Opt-Out**: Gunakan NSEC3 (dengan iterations `0` sesuai RFC 9276) alih-alih NSEC biasa agar attacker tidak mudah melakukan *zone walking*.
- **Zero-Downtime Rollover & Migrasi NS**: Jangan pernah mengganti nameserver saat DNSSEC aktif tanpa menyinkronkan DS record! Alur aman: hapus DS di registrar -> tunggu 2x TTL DS (biasanya 24–48 jam) -> pindah nameserver -> aktifkan DNSSEC baru -> publikasikan DS baru.

```bash
# Verifikasi rantai kepercayaan DNSSEC end-to-end
dig +dnssec +multi example.com SOA
delv @1.1.1.1 example.com A +rtrace
```

## 3. Anycast Routing & Stateful Caveats
- **Cara Kerja**: Beberapa PoP geografis mengiklankan prefix IP yang sama (`/24` minimal untuk IPv4, `/48` untuk IPv6) via BGP. Router internet mengarahkan paket pengguna ke PoP terdekat secara topologis, sekaligus menyerap serangan DDoS volumetrik secara lokal.
- **Kapan Anycast Aman**: Sangat ideal untuk DNS, CDN HTTP/HTTPS, dan QUIC (yang membawa Connection ID). Jika terjadi *route flap* BGP saat sesi TCP panjang berjalan, gunakan **ECMP consistent hashing** atau sinkronisasi state/proxy termination di edge agar koneksi tidak langsung `RST`.

## 4. Failure Modes & Mitigasi
- **DNSSEC SERVFAIL Total Outage**: Signature RRSIG kadaluarsa atau DS record di registrar tidak cocok dengan DNSKEY di authoritative DNS. Pantau masa berlaku RRSIG otomatis dan uji dengan `DNSViz` / `delv`.
- **BGP Flapping / Route Leak**: Terapkan `route-map` ketat (inbound & outbound filter) dan batas `maximum-prefix`.

## 5. Standar Output
- Sajikan konfigurasi FRR/BIRD dengan prefix-list + BFD, checklist langkah rollover DNSSEC aman beserta perintah `dig`/`delv`, dan pertimbangan arsitektur Anycast.
