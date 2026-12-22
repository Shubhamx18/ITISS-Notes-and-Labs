# ITISS Notes

Notes, lab guides, and scripts from the **ITISS** (Information Technology Infrastructure, Systems & Security) coursework at ACTS, Pune.

Covers Linux administration, computer networks, firewalls & network security, PKI, DevOps tooling, and offensive/defensive security concepts.

> **Note:** Labs reference course-specific VM setups and internal IP ranges. Treat everything here as teaching material for your own lab environment, not production-ready configuration.

---

## 📁 Contents

| Folder | Topic | What's inside |
|---|---|---|
| [`APC/`](./APC) | Databases | SQL from fundamentals to joins, aggregation, and subqueries |
| [`COSA-ITISS/`](./COSA-ITISS) | Linux Administration | Shell scripting series + server setup guides (Apache, Samba, Squid, FTP/NFS, DHCP, mail) |
| [`DevOps/`](./DevOps) | DevOps | Git/GitHub, Docker Compose, Kubernetes, AWS (EC2, S3, VPC, Lambda) |
| [`FCN/`](./FCN) | Computer Networks | OSI & TCP/IP models, Ethernet, wireless, exam revision notes |
| [`NDC/`](./NDC) | Network & Firewall Security | iptables, reverse proxy, Squid, OpenVPN, Snort IDS, Nagios monitoring |
| [`PKI/`](./PKI) | Public Key Infrastructure | CA hierarchies, HTTPS, email signing/encryption, digital signatures |
| [`SECURITY-CONCEPT/`](./SECURITY-CONCEPT) | Security Concepts | InfoSec foundations, Metasploit, MITM, web exploitation, OSINT, Google/Shodan dorks |

---

## 📂 Folder details

### `APC/` — Advanced Programming Concepts
SQL notes: creating databases and tables → querying (`SELECT`, `WHERE`, `JOIN`) → aggregation (`GROUP BY`, `HAVING`, subqueries) → cheat sheet.

### `COSA-ITISS/` — Core OS & Administration
- Shell scripting lab series (`01`–`07_SHELL_SCRIPTING.pdf`)
- Service hardening & setup guides: Apache, Samba, Squid, shared web hosting, FTP/NFS, proxy, DHCP, mail, CUPS, HTTP headers

### `DevOps/`
- `Github.md` — Git & GitHub basics
- `Docker_Compose.md` — Multi-container setups (Nginx, Python, MySQL)
- `Kubernetes.md` — Pods and deployments
- `ec2-vps-s3-iam.md` — EC2, S3, VPC on AWS
- `AWS Lambda.md` — Serverless functions

### `FCN/` — Fundamentals of Computer Networks
- `computer_networks.md` — Syllabus-based exam notes
- `Fcn_old.md` — Full revision cheat sheet with MCQs

### `NDC/` — Network Design & Configuration
| Subfolder | Covers |
|---|---|
| `IPtables/` | Core iptables + LAN↔WAN routing |
| `iptables-firewall-defense/` | Rate-limiting & auto-ban modules (`limit`, `connlimit`, `hashlimit`, `recent`) |
| `Firewall/` | Reference PDFs — port forwarding, GeoIP blocking, Firewalld, pfSense, Wireshark |
| `ReverseProxy/` | Nginx reverse proxy (Rocky Linux) |
| `Squid/` | Squid proxy setup & content blocking |
| `OPEN_VPN/` | OpenVPN remote-access lab (3-VM topology) |
| `Snort-cli-installationOn-firewall/` | Snort IDS install + attack/alert walkthrough |
| `Nagios_Monitoring/` | Nagios Core install & host monitoring |
| `IP-USERNAME-SCAN-FOR-SSH/` | SSH discovery/credential lab scripts — **own lab network only** |

### `PKI/`
Four practicals — email signing/encryption (XCA + Thunderbird), Root CA → HTTPS via OpenSSL/BIND/Apache, ciphers & hashing in CrypTool, and PDF digital signatures (XCA + Adobe) — plus a GUI walkthrough and setup scripts.

### `SECURITY-CONCEPT/`
Numbered PDF notes following the course sequence: InfoSec foundations → ethical hacking & Nmap → Metasploit (Windows/Linux/Android) → ARP/MITM → social engineering → web exploitation (LFI/RFI/XSS/SQLi) → HTTP/cookies/API security → OSINT.

Includes [`google-shodan-github-dorks/`](./SECURITY-CONCEPT/google-shodan-github-dorks) — a reference set of Google/Shodan search queries for finding exposed assets on a domain you own or are authorized to test. Start at `00-index.md`.

---

## ⚠️ Usage notes

- Scripts assume the lab environments described alongside them (CentOS Stream 9 / Rocky Linux VMs, specific subnets). Review before running elsewhere.
- Anything involving scanning, dorking, or credential testing is for **your own systems or an authorized lab/test environment only**.
