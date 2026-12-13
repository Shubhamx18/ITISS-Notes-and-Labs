# Snort auto-setup for CentOS Stream 9

`snort.sh` installs Snort 2.9.20 as an intrusion detection system. It alerts on traffic but does not block it.

It detects your network interface and subnet automatically, and detects them again when Snort restarts or your IP changes.

## Quick start

```bash
chmod +x snort.sh
sudo ./snort.sh
```

## Use

Start Snort:

```bash
sudo systemctl start snort
```

Watch alerts:

```bash
sudo tail -f /var/log/snort/alert
```
