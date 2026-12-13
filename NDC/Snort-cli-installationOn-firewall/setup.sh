#!/usr/bin/env bash
# Snort 2.9.20 installer for CentOS Stream 9 (x86_64)
# Usage: sudo ./snort.sh
# Optional: sudo IFACE=ens160 HOME_NET=192.168.1.0/24 ./snort.sh
set -euo pipefail
trap 'echo "[!] Failed at line $LINENO: $BASH_COMMAND" >&2' ERR

[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0"; exit 1; }
[[ $(uname -m) == x86_64 ]] || { echo "Only x86_64 is supported."; exit 1; }

BASE_URL="https://www.snort.org/downloads/snort"
SNORT_RPM="snort-2.9.20-1.f35.x86_64.rpm"
SNORT_MD5="00de24824861fee18b1b9c1223e5eac6"
DAQ_TAR="daq-2.0.7.tar.gz"
DAQ_MD5="60e5ddcafb985fac7374884d28f299d1"
CONF="/etc/snort/snort.conf"

fetch() {  # file md5
  [[ -f $1 ]] || { wget -O "$1.part" "$BASE_URL/$1" && mv "$1.part" "$1"; }
  echo "$2  $1" | md5sum -c - || { echo "Bad download. Delete $PWD/$1 and retry."; exit 1; }
}

echo "[1/6] Installing dependencies"
dnf install -y epel-release dnf-plugins-core
dnf config-manager --set-enabled crb
dnf install -y gcc gcc-c++ make rpm-build autoconf automake libtool flex bison wget \
  libpcap-devel libnetfilter_queue-devel libdnet libdnet-devel pcre pcre-devel \
  zlib zlib-devel xz-devel libnghttp2 ethtool iproute python3

cd /root

echo "[2/6] Installing DAQ"
if ! rpm -q daq >/dev/null 2>&1; then
  fetch "$DAQ_TAR" "$DAQ_MD5"
  rpmbuild -tb "$DAQ_TAR"
  dnf install -y /root/rpmbuild/RPMS/x86_64/daq-2.0.7-*.rpm
fi

echo "[3/6] Installing Snort"
if ! rpm -q snort >/dev/null 2>&1; then
  fetch "$SNORT_RPM" "$SNORT_MD5"
  dnf install -y "./$SNORT_RPM"
fi
DNET=$(ls /usr/lib64/libdnet.so.1* 2>/dev/null | head -n1 || true)
[[ -n $DNET && ! -e /usr/lib64/libdnet.1 ]] && ln -s "$DNET" /usr/lib64/libdnet.1
ldconfig
snort -V

echo "[4/6] Configuring Snort"
[[ -f $CONF.bak ]] || cp "$CONF" "$CONF.bak"
sed -i -E \
  -e 's|^ipvar EXTERNAL_NET .*|ipvar EXTERNAL_NET !$HOME_NET|' \
  -e 's|^var RULE_PATH .*|var RULE_PATH /etc/snort/rules|' \
  -e 's|^var SO_RULE_PATH .*|var SO_RULE_PATH /etc/snort/so_rules|' \
  -e 's|^var PREPROC_RULE_PATH .*|var PREPROC_RULE_PATH /etc/snort/preproc_rules|' \
  -e 's|^var WHITE_LIST_PATH .*|var WHITE_LIST_PATH /etc/snort/rules|' \
  -e 's|^var BLACK_LIST_PATH .*|var BLACK_LIST_PATH /etc/snort/rules|' "$CONF"

# Disable rule files that are not shipped; keep local.rules
sed -i -E '/^include \$RULE_PATH\/local\.rules/! s|^include \$RULE_PATH/|#&|' "$CONF"
grep -q '^include \$RULE_PATH/local\.rules' "$CONF" || echo 'include $RULE_PATH/local.rules' >> "$CONF"
grep -q '^output alert_fast' "$CONF" || echo 'output alert_fast: alert' >> "$CONF"

# Point to the libraries the RPM actually installed
ENGINE=$(rpm -ql snort | grep -m1 'libsf_engine\.so$' || true)
PREPROC=$(rpm -ql snort | grep -m1 '_dynamicpreprocessor/.*\.so' || true)
[[ -n $ENGINE ]] && sed -i "s|^dynamicengine .*|dynamicengine $ENGINE|" "$CONF"
[[ -n $PREPROC ]] && sed -i "s|^dynamicpreprocessor directory .*|dynamicpreprocessor directory $(dirname "$PREPROC")|" "$CONF"

id snort >/dev/null 2>&1 || useradd -r -s /sbin/nologin snort
mkdir -p /etc/snort/rules /var/log/snort /usr/local/lib/snort_dynamicrules
touch /etc/snort/rules/{white_list.rules,black_list.rules,local.rules}
chown -R snort:snort /var/log/snort /usr/local/lib/snort_dynamicrules

add_rule() {  # sid rule
  grep -q "sid:$1;" /etc/snort/rules/local.rules || echo "$2" >> /etc/snort/rules/local.rules
}
add_rule 1000001 'alert icmp $HOME_NET any -> $EXTERNAL_NET any (msg:"Ping from LAN"; itype:8; sid:1000001; rev:1;)'
add_rule 1000002 'alert icmp $EXTERNAL_NET any -> $HOME_NET any (msg:"Ping into LAN"; itype:8; sid:1000002; rev:1;)'

# Settings file: empty values mean auto-detect
cat > /etc/sysconfig/snort-auto <<EOF
IFACE="${IFACE:-}"
HOME_NET="${HOME_NET:-}"
EOF

# Launcher: detects the network every time Snort starts
cat > /usr/local/sbin/snort-run <<'EOF'
#!/usr/bin/env bash
# snort-run [show|config|start]
set -euo pipefail
CONF=/etc/snort/snort.conf
source /etc/sysconfig/snort-auto

dev="" net=""
for _ in {1..30}; do
  dev="$IFACE"
  [[ -n $dev ]] || dev=$(ip -4 route show default | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
  [[ -n $dev ]] || dev=$(ip -4 -o addr show scope global | awk '{print $2; exit}')
  net="$HOME_NET"
  if [[ -z $net && -n $dev ]]; then
    net=$({ ip -4 -o addr show dev "$dev" scope global || true; } | awk '{print $4}' | python3 -c '
import sys, ipaddress
n = sorted({str(ipaddress.ip_interface(l.strip()).network) for l in sys.stdin if l.strip()})
print(n[0] if len(n) == 1 else "[" + ",".join(n) + "]" if n else "")')
  fi
  [[ -n $dev && -n $net ]] && break
  sleep 2
done
[[ -n $dev && -n $net ]] || { echo "No network found. Set IFACE/HOME_NET in /etc/sysconfig/snort-auto"; exit 1; }

echo "Interface: $dev | HOME_NET: $net"
[[ ${1:-start} == show ]] && exit 0
sed -i -E "s|^ipvar HOME_NET .*|ipvar HOME_NET $net|" "$CONF"
[[ ${1:-start} == config ]] && exit 0

# Offloading merges packets and can hide traffic from Snort
ethtool -K "$dev" gro off lro off >/dev/null 2>&1 || true
exec "$(command -v snort)" -q -k none -u snort -g snort -c "$CONF" -i "$dev" -l /var/log/snort
EOF
chmod 755 /usr/local/sbin/snort-run

echo "[5/6] Validating configuration"
/usr/local/sbin/snort-run config
if ! snort -T -c "$CONF" > /tmp/snort_test.log 2>&1; then
  tail -n 20 /tmp/snort_test.log
  echo "[!] Validation failed. Full log: /tmp/snort_test.log"
  exit 1
fi

echo "[6/6] Starting service"
cat > /etc/systemd/system/snort.service <<'EOF'
[Unit]
Description=Snort NIDS (auto-detected network)
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
ExecStart=/usr/local/sbin/snort-run start
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# Restart Snort when the IP or network changes
if [[ -d /etc/NetworkManager/dispatcher.d ]]; then
  cat > /etc/NetworkManager/dispatcher.d/90-snort <<'EOF'
#!/bin/sh
case "$2" in up|dhcp4-change) systemctl --no-block try-restart snort.service ;; esac
EOF
  chmod 755 /etc/NetworkManager/dispatcher.d/90-snort
fi

systemctl disable --now snortd >/dev/null 2>&1 || true
systemctl daemon-reload
systemctl enable snort
systemctl restart snort
sleep 5
if ! systemctl is-active --quiet snort; then
  journalctl -u snort -n 30 --no-pager
  exit 1
fi

/usr/local/sbin/snort-run show
echo "[OK] Snort is running. Test: ping -c 3 8.8.8.8 && sudo tail /var/log/snort/alert"
