# ITISS Notes

A collection of notes, lab guides, and scripts covering Linux administration, computer networks, firewalls & network security, PKI, DevOps tooling, and offensive/defensive security concepts.

> **Note:** Labs reference specific VM setups and internal/lab IP ranges. Treat everything here as study material for your own lab environment, not production-ready configuration.

---

## 📁 Contents

| Folder | Topic | What's inside |
|---|---|---|
| [`APC/`](./APC) | Databases | SQL from fundamentals to joins, aggregation, and subqueries |
| [`COSA-ITISS/`](./COSA-ITISS) | Linux Administration | Shell scripting series + server setup guides |
| [`DevOps/`](./DevOps) | DevOps | Git/GitHub, Docker Compose, Kubernetes, AWS |
| [`FCN/`](./FCN) | Computer Networks | OSI & TCP/IP models, revision notes |
| [`NDC/`](./NDC) | Network & Firewall Security | iptables, reverse proxy, VPN, IDS, monitoring |
| [`PKI/`](./PKI) | Public Key Infrastructure | CA hierarchies, HTTPS, signing, encryption |
| [`SECURITY-CONCEPT/`](./SECURITY-CONCEPT) | Security Concepts | InfoSec foundations through web exploitation, OSINT, and search-engine recon |

---

## 📂 Folder details

### `APC/` — Advanced Programming Concepts
- `db.md` — SQL notes: creating databases and tables → querying (`SELECT`, `WHERE`, `JOIN`) → aggregation (`GROUP BY`, `HAVING`, subqueries) → cheat sheet.

### `COSA-ITISS/` — Core OS & Administration
- `Linux.md` — Linux fundamentals: OS types, the kernel, shell history.
- `01`–`07_SHELL_SCRIPTING.pdf` — Shell scripting lab series.
- `APACHE_SERVER_HARDNING.pdf`, `SAMBA.pdf`, `SQUID_CONFIGURE.pdf`, `SHARED_WEB_HOSTING.pdf`, `FTP_NFS.pdf`, `PROXY_SERVER_SETUP.pdf`, `DHCP_CONFIGURATION.pdf`, `MAILSERVER.pdf`, `CUPS_SERVICE.pdf`, `NETWORK_1.pdf`, `HTTP_HEADER_&_CONFIGURATION.pdf` — Setup and hardening guides for common Linux server roles.

### `DevOps/`
- `Github.md` — Git & GitHub basics.
- `Docker_Compose.md` — Multi-container setups (Nginx, Python, MySQL with volumes).
- `Kubernetes.md` — Cluster setup, pods, and deployments.
- `ec2-vps-s3-iam.md` — EC2, S3, and VPC on AWS.
- `AWS Lambda.md` — Serverless functions.

### `FCN/` — Fundamentals of Computer Networks
- `computer_networks.md` — Core networking notes: internetworking, OSI model, Ethernet, wireless, cabling.
- `Fcn_old.md` — Fuller revision/cheat-sheet version with MCQ-style review.

### `NDC/` — Network Design & Configuration

| Subfolder / file | Covers |
|---|---|
| `IPtables/` | Core iptables concepts + a LAN↔WAN routing script |
| `iptables-firewall-defense/` | Rate-limiting & auto-ban labs using the `limit`, `connlimit`, `hashlimit`, and `recent` iptables modules |
| `Firewall/` | Reference PDFs — port forwarding, GeoIP blocking, Firewalld, pfSense, Wireshark, iptables cheat sheets |
| `ReverseProxy/` | Nginx reverse proxy lab |
| `Squid/` | Squid proxy setup and content blocking |
| `OPEN_VPN/` | OpenVPN remote-access lab across a multi-VM topology |
| `Snort-cli-installationOn-firewall/` | Automated Snort IDS setup + an attack/alert walkthrough |
| `Nagios_Monitoring/` | Nagios Core installation and host monitoring setup |
| `IP-USERNAME-SCAN-FOR-SSH/` | SSH discovery/credential-check lab scripts — **for your own lab network only** |
| `firewall-web-and-ssh-forwarding.md` | Port forwarding for web and SSH traffic |

### `PKI/` — Public Key Infrastructure
- `PKI-Practical-1-Email-Sign-Encrypt-XCA-Thunderbird.md` — Signing and encrypting email with XCA and Thunderbird.
- `PKI-Practical-2-OpenSSL-CA-DNS-Apache-HTTPS.md` — Root CA → Sub CA → HTTPS site using OpenSSL, BIND DNS, and Apache.
- `PKI-Practical-3-CrypTool-Ciphers-Hash-AES-RSA-DH.md` — Ciphers, hashing, and AES/RSA/Diffie-Hellman practice in CrypTool.
- `PKI-Practical-4-Digital-Signature-XCA-Adobe.md` — Digitally signing a PDF with XCA and Adobe.
- `may-i-erase.md` — Hosting an HTTPS site with XCA, BIND9, and Apache2.
- `SiteSecure.sh` — Script automating the PKI directory and certificate setup steps.
- `XCA-GUI/` — `guide.md` (step-by-step HTTPS lab via the XCA GUI) + `setup_bind_apache.sh` (BIND9 + Apache HTTPS setup script).

### `SECURITY-CONCEPT/`
26 numbered PDFs, in teaching order:

| # | Topic |
|---|---|
| 01 | InfoSec foundations & the CIA triad |
| 02 | Ethical hacking basics & frameworks |
| 03 | Nmap lab |
| 04 | Nessus scanner lab |
| 05–07 | Metasploit on Windows, Linux, Android |
| 08 | Metasploit persistence & maintaining access |
| 09–10 | ARP poisoning & man-in-the-middle attacks |
| 11 | Ettercap, Driftnet & Wireshark — network analysis and info gathering |
| 12 | ARP/DNS spoofing, fake webserver & social engineering (SEToolkit, Zphisher) |
| 13–14 | Web app exploitation workflows (incl. PHP Meterpreter reverse shell) |
| 15 | HTTP versions |
| 16 | API logic & architecture |
| 17 | DNS record types |
| 18 | Cookie & session security |
| 19 | Burp Suite |
| 20 | LFI (local file inclusion) |
| 21 | RFI (remote file inclusion) |
| 22 | Cross-site scripting (XSS) |
| 23 | SQL injection |
| 24 | Subdomain discovery |
| 25 | OSINT, SEO & web crawling |
| 26 | Leaked Shodan API keys |

Plus:
- `etcpasswd.txt` — Sample file used in one of the lab exercises.
- [`google-shodan-github-dorks/`](./SECURITY-CONCEPT/google-shodan-github-dorks) — A 25-part reference set of Google and Shodan search queries for finding exposed assets on a domain you own or are authorized to test. Start at `00-index.md`. Each numbered file covers one category:
  - Recon: subdomains, exposed files, code leaks, cloud storage
  - Vulnerable parameters: XSS, SQLi, SSRF, LFI, RCE, open redirect
  - Targets: admin panels, CMS fingerprinting (WordPress, Drupal, Joomla), APIs, file uploads
  - Platform-specific: JFrog, Firebase, Apache status pages
  - Programs: bug bounty listings
  - `25-shodan-dorks.md` — Shodan-specific search queries

---

## ⚠️ Usage notes

- Scripts assume the lab environments described alongside them (CentOS Stream 9 / Rocky Linux VMs, specific subnets). Review before running elsewhere.
- Anything involving scanning, dorking, or credential testing is for **your own systems or an authorized lab/test environment only**.
