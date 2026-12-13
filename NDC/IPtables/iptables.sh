#!/bin/bash
# Start iptables with LAN -> WAN routing (CentOS Stream 9)
set -euo pipefail

WAN=ens160
LAN=ens224
LAN_NET=192.168.125.0/24

[ "$EUID" -eq 0 ] || { echo "Run with sudo"; exit 1; }
for i in "$WAN" "$LAN"; do
  ip link show "$i" >/dev/null 2>&1 || { echo "Interface $i not found"; exit 1; }
done

# only one firewall service should load rules
systemctl disable --now nftables 2>/dev/null || true
systemctl enable --now iptables

# back up current rules
BACKUP=/root/iptables.$(date +%F-%H%M%S).bak
iptables-save > "$BACKUP"

# IP forwarding
echo 'net.ipv4.ip_forward = 1' > /etc/sysctl.d/99-forward.conf
sysctl -q -p /etc/sysctl.d/99-forward.conf

# add a rule only if it is missing, so the script is safe to re-run
iptables -t nat -C POSTROUTING -s "$LAN_NET" -o "$WAN" -j MASQUERADE 2>/dev/null ||
  iptables -t nat -A POSTROUTING -s "$LAN_NET" -o "$WAN" -j MASQUERADE

# appended, so your own DROP rules stay above these
iptables -C FORWARD -i "$LAN" -o "$WAN" -s "$LAN_NET" -j ACCEPT 2>/dev/null ||
  iptables -A FORWARD -i "$LAN" -o "$WAN" -s "$LAN_NET" -j ACCEPT
iptables -C FORWARD -i "$WAN" -o "$LAN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT 2>/dev/null ||
  iptables -A FORWARD -i "$WAN" -o "$LAN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# if the default REJECT rule exists, move it below the rules above
REJECT=(FORWARD -j REJECT --reject-with icmp-host-prohibited)
if iptables -C "${REJECT[@]}" 2>/dev/null; then
  iptables -D "${REJECT[@]}"
  iptables -A "${REJECT[@]}"
fi

service iptables save

echo "== Status =="
systemctl is-active iptables
iptables -L FORWARD -n -v --line-numbers
iptables -t nat -L POSTROUTING -n -v
echo "Backup saved to $BACKUP"
