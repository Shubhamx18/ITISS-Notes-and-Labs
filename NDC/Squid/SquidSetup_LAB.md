# Squid Setup & Blocking Guide

## 1. Install Squid & Open Firewall

```bash
# Install Squid
sudo dnf install -y squid

# Backup original config
sudo cp /etc/squid/squid.conf /etc/squid/squid.conf.bak

# Allow Squid (port 3128) in firewall
sudo firewall-cmd --zone=public --add-service=squid --permanent
sudo firewall-cmd --reload

# Enable and start Squid
sudo systemctl enable --now squid
```

## 2. Configure Allow, IP Block & Domain Block

```bash
# Edit Squid configuration
sudo vi /etc/squid/squid.conf
```

Add these rules inside `/etc/squid/squid.conf`:

```squid
# Allow client network
acl internet_allow src 192.168.206.0/24

# Block specific client IP or network
acl banned1 src 172.18.90.100/32

# Block domains (space-separated; leading dot includes subdomains)
acl blocksite1 dstdomain .facebook.com .youtube.com

# Apply rules (deny before allow)
http_access deny banned1
http_reply_access deny banned1
http_access deny blocksite1
http_access allow internet_allow
http_access allow localhost
http_access deny all

http_port 3128
```

## 3. Apply & Test

```bash
# Check syntax
sudo squid -k parse

# Reload config without dropping connections
sudo squid -k reconfigure

# Test blocked site from client (expect 403)
curl -x http://<SQUID_SERVER_IP>:3128 -I http://facebook.com

# Test allowed site from client (expect 200/301/302)
curl -x http://<SQUID_SERVER_IP>:3128 -I http://example.com

# View access log on Squid server
sudo tail -n 10 /var/log/squid/access.log
```