---
name: siem-wazuh-threat-detection
title: SIEM, Wazuh & Detection Engineering Operations
category: security
weight: 4
summary: Operasional deteksi ancaman dengan Wazuh/SIEM: FIM, auditd log ingestion, custom XML/Sigma rules, MITRE ATT&CK mapping, active response aman, dan pengurangan false positive.
triggers: wazuh, siem, threat detection, sigma rules, mitre att&ck, file integrity monitoring, fim, soc detection, auditd
---

# SIEM, Wazuh & Detection Engineering Operations

Memasang SIEM atau **Wazuh** dengan aturan default tanpa tuning akan membanjiri tim dengan ribuan alert palsu per hari hingga tak ada yang membacanya. **Detection Engineering** memperlakukan aturan deteksi seperti kode produksi: teruji, terpetakan ke **MITRE ATT&CK**, ber-signal tinggi, dan memiliki playbook triase jelas.

## 1. Arsitektur Wazuh & Sumber Telemetri Kritis
Jangan hanya mengandalkan `/var/log/auth.log`! Kumpulkan empat sumber telemetri berdaya deteksi tinggi:
1. **Linux `auditd` (Execve & Privilege Escalation)**: Mencatat seluruh eksekusi perintah (termasuk argumen lengkap, UID/EUID, parent PID), modifikasi `/etc/passwd`, `/etc/sudoers`, dan `crontab`.
2. **File Integrity Monitoring (FIM / `syscheck`)**: Mode `realtime="yes" whodata="yes"` pada direktori kritis (`/etc`, `/usr/bin`, `/var/www`, SSH `authorized_keys`) untuk mendeteksi webshell atau backdoor seketika.
3. **Cloud & Identity Logs**: AWS CloudTrail, GCP Audit Logs, Entra ID / Google Workspace Sign-In Logs, dan Kubernetes Audit Logs.
4. **Network & Web Edge**: WAF block logs, Nginx/Envoy access logs, dan DNS query logs (deteksi DNS tunneling / C2 domain baru).

## 2. Menulis Custom Detection Rules (Wazuh XML & Sigma)
- Gunakan **Sigma** sebagai format aturan vendor-agnostic (bisa dikonversi ke Wazuh, Elastic KQL, Splunk SPL via `sigma-cli`) dan simpan seluruh custom rule di repositori Git dengan unit test (`wazuh-logtest`).
- **Contoh Wazuh Custom Rule** (deteksi reverse shell atau download-and-execute mencurigakan, dipetakan ke MITRE `T1059.004`):
```xml
<group name="local,linux,threat_hunting,">
  <rule id="100150" level="12">
    <if_sid>80700</if_sid>
    <field name="audit.execve.a0">^(/usr/bin/)?(curl|wget|bash|sh|nc|python3)$</field>
    <match>/dev/tcp/|base64 -d|chmod +x /tmp/|curl.*\|.*sh</match>
    <description>Potential reverse shell or staged payload execution detected</description>
    <mitre>
      <id>T1059.004</id>
      <id>T1105</id>
    </mitre>
  </rule>
</group>
```

## 3. Active Response: Hati-Hati Self-DoS!
- Jangan langsung mengaktifkan `firewall-drop` otomatis pada rule yang rentan false positive atau IP shared NAT/Cloudflare — attacker bisa memalsukan header atau memicu pemblokiran IP kantor/load balancer Anda sendiri!
- Selalu whitelist IP infrastruktur tepercaya (`<white_list>`), mulai rule baru di mode alert-only selama 1–2 minggu, dan batasi Active Response otomatis hanya pada deteksi berkepastian sangat tinggi (mis. brute-force SSH murni dari IP eksternal dengan durasi blokir terbatas 10–30 menit).

## 4. Operasional Indexer & Tuning False Positive
- **ILM (Index Lifecycle Management)**: Terapkan kebijakan rotasi indeks OpenSearch/Wazuh Indexer (`hot` 30 hari di SSD -> `cold/snapshot` ke S3 selama 1 tahun -> `delete`) agar disk tidak penuh dan mematikan ingest SIEM!
- **Suppress Noise secara Spesifik**: Jangan menonaktifkan seluruh rule ID! Buat child rule (`level="0"`) yang mengecualikan hanya kombinasi spesifik `(srcip + user + process)` yang sah (mis. scanner internal resmi).

## 5. Standar Output
- Sajikan konfigurasi `ossec.conf` / `auditd` rules, custom Wazuh XML atau Sigma rule lengkap dengan MITRE ATT&CK ID, perintah validasi `wazuh-logtest`, serta playbook triase analis SOC.
