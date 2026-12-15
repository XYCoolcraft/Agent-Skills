---
name: webrtc-video-audio-streaming
title: WebRTC Real-Time Video, Audio & DataChannel Engineering
category: code
weight: 3
summary: Membangun aplikasi video/audio call dan layar berbagi real-time dengan WebRTC: signaling, STUN/TURN (coturn), SFU (LiveKit/Mediasoup), dan simulcast.
triggers: webrtc, rtcpeerconnection, stun turn, coturn, sfu mediasoup, video call web, screenshare webrtc, datachannel
---

# WebRTC Real-Time Video, Audio & DataChannel Engineering

Demo WebRTC P2P bekerja mulus di Wi-Fi lokal, lalu gagal total pada 20–30% pengguna nyata di balik Symmetric NAT, jaringan seluler 4G/5G, atau firewall kantor jika tidak dilengkapi TURN server dan topologi SFU yang tepat.

## 1. Topologi & Skalabilitas
- **P2P Mesh (`RTCPeerConnection` langsung)**: Hanya layak untuk **2–4 peserta**. Di atas 4 peserta, bandwidth upload klien meledak O(N) dan CPU encoding habis.
- **SFU (Selective Forwarding Unit — LiveKit / Mediasoup / Ion / Janus)**: Wajib untuk > 4 peserta. Setiap klien hanya upload 1 stream (atau 3 layer **Simulcast** 180p/360p/720p), lalu SFU meneruskan kualitas yang sesuai dengan bandwidth & ukuran tile masing-masing penerima.

## 2. Signaling, ICE & NAT Traversal Andal
- **Perfect Negotiation Pattern**: Terapkan pola *polite vs impolite peer* agar kedua sisi yang memanggil `createOffer()` bersamaan (*glare*) tidak saling mengunci.
- **Trickle ICE**: Kirim ICE candidate satu per satu segera saat ditemukan (jangan menunggu `iceGatheringState === 'complete'` yang menambah jeda 3–10 detik!).
- **STUN + TURN (coturn)**: Wajib sediakan **TURN server ber-TLS pada port 443** dengan kredensial temporer (HMAC time-limited REST auth) agar pengguna di firewall perusahaan ketat tetap bisa tersambung.
- Tangani **ICE Restart** otomatis saat user berpindah jaringan dari Wi-Fi ke 4G tanpa memutus panggilan.

## 3. Kualitas Media & Diagnostik (`getStats()`)
- Pantau secara berkala `pc.getStats()`: *RTT*, *packetLoss*, *jitter*, *availableOutgoingBitrate*, dan *framesDropped* untuk menampilkan indikator kualitas jaringan dan otomatis menurunkan resolusi/matikan kamera saat bandwidth kritis.
- Bersihkan seluruh `MediaStreamTrack.stop()` dan tutup `RTCPeerConnection` saat keluar agar lampu kamera/mikrofon pengguna benar-benar mati!

## 4. Standar Output
- Sertakan alur signaling WebSocket, implementasi Perfect Negotiation + Trickle ICE, konfigurasi `coturn` aman, dan checklist debugging `chrome://webrtc-internals`.
