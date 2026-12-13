# Snort 2 Attack & Alert Guide

## Lab Setup
- **Snort Host (`master@localhost`):** Snort `2.9.20 GRE (Build 82)`
- **Interfaces:** `ens160` (`192.168.74.156/24`), `ens224` (`192.168.125.10/24`)
- **Rules File:** `/etc/snort/rules/local.rules`
- **Config File:** `/etc/snort/snort.conf`
- **Log Directory:** `/var/log/snort`

> Swap `ens160` and `192.168.74.156` with `ens224` and `192.168.125.10` when using the second interface.

---

## 1. Add Rules & Validate (`master@localhost`)

```bash
# Add custom rules (unique SIDs >= 1000000)
sudo tee -a /etc/snort/rules/local.rules >/dev/null <<'EOF'
alert icmp any any -> any any (msg:"ICMP Ping Flood Detected"; itype:8; detection_filter:track by_src, count 20, seconds 1; sid:1000010; rev:1;)
alert tcp any any -> any any (msg:"TCP SYN Flood Detected"; flags:S; detection_filter:track by_src, count 30, seconds 1; sid:1000020; rev:1;)
alert udp any any -> any any (msg:"UDP Flood Detected"; detection_filter:track by_src, count 30, seconds 1; sid:1000030; rev:1;)
alert tcp any any -> any 22 (msg:"Possible SSH Brute Force"; flags:S; detection_filter:track by_src, count 10, seconds 10; sid:1000050; rev:1;)
EOF

# Validate config and rules
sudo snort -T -c /etc/snort/snort.conf -i ens160
```

---

## 2. Watch Live Alerts (`master@localhost`)

```bash
# Stream alerts live in console
sudo snort -c /etc/snort/snort.conf -i ens160 -A console -q
```

---

## 3. Attack From Kali (`192.168.74.156`)

```bash
# Ping flood (stop with Ctrl+C after ~2-3s)
sudo ping -f 192.168.74.156

# SYN scan
sudo nmap -sS -T4 -p 22,80,443,3128 192.168.74.156

# SYN flood on port 80 (stop with Ctrl+C after ~2-3s)
sudo hping3 -S -p 80 --flood 192.168.74.156

# UDP flood on port 53 (stop with Ctrl+C after ~2-3s)
sudo hping3 --udp -p 53 --flood 192.168.74.156

# SSH connection burst on port 22 (stop with Ctrl+C after ~2-3s)
sudo hping3 -S -p 22 -i u50000 192.168.74.156
```

---

## 4. Check Log Storage (`master@localhost`)

```bash
# List files in /var/log/snort
ls -la /var/log/snort

# View recent alerts (if file alerting is enabled)
sudo tail -n 30 /var/log/snort/alert* 2>/dev/null

# Watch alerts live from log file in a second terminal
sudo tail -f /var/log/snort/alert* 2>/dev/null
```