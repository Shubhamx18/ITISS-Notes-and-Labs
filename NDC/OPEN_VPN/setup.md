# OpenVPN lab on CentOS Stream 8 or 9 (3 VMs)

| VM | Hostname | Adapters | IP used here |
|----|----------|----------|--------------|
| VPN server | `openvpnserver` | Bridged + Host-only | WAN by DHCP, LAN `192.168.170.5` |
| VPN client | `vpnclient` | Bridged | DHCP |
| Internal server | `internalserver` | Host-only | `192.168.170.10` |

Check your names and addresses with `ip -br a` and change them below if they differ.
`ens160` = bridged card, `ens224` = host-only card.

Use a fresh VM for the server. A machine where you masked firewalld for the iptables lab will not work with step 1.6.

## 0. All three VMs

```bash
sudo -i
# run only the line for that VM
hostnamectl set-hostname openvpnserver     # VPN server
hostnamectl set-hostname vpnclient         # VPN client
hostnamectl set-hostname internalserver    # internal server
timedatectl set-timezone Asia/Kolkata
id admin &>/dev/null || useradd admin
passwd admin
usermod -aG wheel admin
```

Update the server and VPN client now with `dnf update -y`. Update the internal server after step 1.6.

`client1` in the certificate commands is the name of the VPN certificate, not the hostname. Keep it as written.

## 1. VPN server (as root: `sudo -i`)

### 1.1 LAN address and packages

```bash
CON=$(nmcli -g GENERAL.CONNECTION device show ens224)
nmcli con mod "$CON" ipv4.method manual ipv4.addresses 192.168.170.5/24 ipv4.never-default yes
nmcli con up "$CON"

sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
setenforce 0

echo 'net.ipv4.ip_forward = 1' > /etc/sysctl.d/99-openvpn.conf
sysctl --system >/dev/null

dnf install -y epel-release
dnf install -y openvpn easy-rsa firewalld
```

### 1.2 Certificates

```bash
mkdir -p /etc/openvpn/easy-rsa
cp -r /usr/share/easy-rsa/3/. /etc/openvpn/easy-rsa/
cd /etc/openvpn/easy-rsa
chmod 700 .

cat > vars <<'EOF'
set_var EASYRSA_DN "cn_only"
set_var EASYRSA_CA_EXPIRE 7500
set_var EASYRSA_CERT_EXPIRE 365
set_var EASYRSA_DIGEST "sha256"
EOF

./easyrsa init-pki
./easyrsa build-ca                          # set a CA password; Common Name: demo-ca
./easyrsa gen-req openvpnserver nopass      # press Enter
./easyrsa sign-req server openvpnserver     # type yes, then CA password
./easyrsa gen-req client1 nopass            # press Enter
./easyrsa sign-req client client1           # type yes, then CA password
./easyrsa gen-dh

cp pki/ca.crt pki/dh.pem pki/issued/openvpnserver.crt pki/private/openvpnserver.key /etc/openvpn/server/
```

### 1.3 Server config

```bash
cat > /etc/openvpn/server/server.conf <<'EOF'
port 1194
proto udp
dev tun
topology subnet
ca ca.crt
cert openvpnserver.crt
key openvpnserver.key
dh dh.pem
server 10.8.0.0 255.255.255.0
push "route 192.168.170.0 255.255.255.0"
ncp-ciphers AES-256-GCM:AES-128-GCM
auth SHA512
tls-version-min 1.2
remote-cert-tls client
keepalive 20 60
persist-key
persist-tun
user nobody
group nobody
verb 3
EOF
```

### 1.4 Start it

```bash
systemctl enable --now openvpn-server@server
systemctl is-active openvpn-server@server
ip -br a show tun0
```

**Check:** `active`, and `tun0` has `10.8.0.1`. If not: `journalctl -u openvpn-server@server -n 30 --no-pager`

### 1.5 Make the client file (one file with all certificates inside)

Run `hostname -I` first. The bridged card's address is the one that is **not** 192.168.170.5.

```bash
SERVER_IP=$(ip -4 -o addr show ens160 | awk '{print $4}' | cut -d/ -f1)
echo "$SERVER_IP"
cd /etc/openvpn/easy-rsa
OUT=/home/admin/client1.ovpn
{
cat <<EOF
client
dev tun
proto udp
remote $SERVER_IP 1194
resolv-retry infinite
nobind
persist-key
persist-tun
remote-cert-tls server
ncp-ciphers AES-256-GCM:AES-128-GCM
auth SHA512
tls-version-min 1.2
verb 3
EOF
echo "<ca>";   cat pki/ca.crt;                  echo "</ca>"
echo "<cert>"; openssl x509 -in pki/issued/client1.crt; echo "</cert>"
echo "<key>";  cat pki/private/client1.key;     echo "</key>"
} > "$OUT"
chown admin:admin "$OUT"
chmod 600 "$OUT"
```

### 1.6 Firewall

```bash
systemctl enable --now firewalld
firewall-cmd --permanent --zone=public --change-interface=ens160
firewall-cmd --permanent --zone=public --change-interface=ens224
firewall-cmd --permanent --zone=public --add-service=openvpn
firewall-cmd --permanent --zone=public --add-masquerade
firewall-cmd --permanent --zone=trusted --add-interface=tun0
firewall-cmd --reload
firewall-cmd --get-active-zones
```

**Check:** `tun0` is under `trusted`; `ens160` and `ens224` are under `public`.

## 2. Internal server

```bash
sudo -i
CON=$(nmcli -g GENERAL.CONNECTION device show ens160)   # its only card; check the name
nmcli con mod "$CON" ipv4.method manual ipv4.addresses 192.168.170.10/24 \
  ipv4.gateway 192.168.170.5 ipv4.dns 8.8.8.8
nmcli con up "$CON"
dnf install -y openssh-server
systemctl enable --now sshd
ping -c 2 192.168.170.5
```

## 3. VPN client (vpnclient)

```bash
sudo dnf install -y epel-release
sudo dnf install -y openvpn openssh-clients

# copy the client file (replace SERVER_BRIDGE_IP)
scp admin@SERVER_BRIDGE_IP:/home/admin/client1.ovpn ~/

sudo openvpn --config ~/client1.ovpn
```

**Check:** you see `Initialization Sequence Completed`. Leave this terminal open.

## 4. Test (second terminal on vpnclient)

```bash
ip -br a show tun0                 # 10.8.0.x
ip route get 192.168.170.10        # must say: dev tun0
ping -c 3 192.168.170.10
ssh admin@192.168.170.10
```

Press `Ctrl+C` in the first terminal and run `ip route get 192.168.170.10` again. It should no longer show `tun0`.

## If something fails

| Problem | Check |
|---------|-------|
| `TLS key negotiation failed` | Wrong server IP, service not running, or firewall step skipped |
| `certificate is not yet valid` | Fix date and time on both VMs (`timedatectl`) |
| Connected, but no ping to `.10` | On server: `sysctl net.ipv4.ip_forward` = 1 and `firewall-cmd --zone=public --query-masquerade` = yes |
| Server does not start | `journalctl -u openvpn-server@server -n 30 --no-pager` |
