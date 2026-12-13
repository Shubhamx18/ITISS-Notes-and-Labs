# Nagios Core, NRPE & NCPA Complete Runbook (Bridged Network)

* **Nagios Server IP:** `*.74.73` (replace `<NAGIOS_SERVER_IP>` with your full IP ending in `.74.73`)
* **Linux NRPE Client IP:** `*.74.174` (replace `<LINUX_CLIENT_IP>` with your full IP ending in `.74.174`)
* **Network Mode:** Bridged

> **Important Host & Path Rules:**
> * Run **Section 1, Section 2, Server steps in Section 3, Section 4 (Server), and Section 5** on the **Nagios Server (`*.74.73`)**.
> * Run **Client steps in Section 3** on the **Linux NRPE Client (`*.74.174`)** (or on `*.74.73` only if you want `nrpe` running locally on the server too).
> * Source builds of Nagios Core and NRPE place configs in `/usr/local/nagios/etc/`, while distro RPMs may use `/etc/nagios/`. The commands below detect or create the required paths safely.

---

## 1. Install Nagios Core (On Nagios Server `*.74.73`)

```bash
sed -i 's/SELINUX=.*/SELINUX=disabled/g' /etc/selinux/config
setenforce 0 || true

yum install -y gcc glibc glibc-common wget unzip httpd php php-cli gd gd-devel openssl-devel net-snmp perl make gettext autoconf net-snmp-utils epel-release automake tar

cd /tmp
wget -O nagioscore.tar.gz https://assets.nagios.com/downloads/nagioscore/releases/nagios-4.5.14.tar.gz
tar xzf nagioscore.tar.gz
cd /tmp/nagios-4.5.14/

./configure
make all
make install-groups-users
usermod -a -G nagios apache
make install
make install-commandmode
make install-config
make install-webconf
make install-daemoninit

systemctl enable httpd.service

if systemctl is-active --quiet firewalld; then
  firewall-cmd --zone=public --add-port=80/tcp
  firewall-cmd --zone=public --add-port=80/tcp --permanent
  firewall-cmd --reload
fi

htpasswd -c /usr/local/nagios/etc/htpasswd.users nagiosadmin
systemctl restart httpd.service
```

### Verify Nagios Core

```bash
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
systemctl status nagios --no-pager
```

---

## 2. Install Nagios Plugins & NRPE Check Plugin (On Nagios Server `*.74.73`)

```bash
yum install -y make gettext automake autoconf wget openssl-devel net-snmp net-snmp-utils epel-release perl-Net-SNMP tar

cd /tmp
wget --no-check-certificate -O nagios-plugins.tar.gz https://github.com/nagios-plugins/nagios-plugins/archive/release-2.2.1.tar.gz
tar zxf nagios-plugins.tar.gz
cd /tmp/nagios-plugins-release-2.2.1/

./tools/setup
./configure
make
make install

mkdir -p /usr/local/nagios/libexec
yum install -y nagios-plugins-nrpe || true
if [ -f /usr/lib64/nagios/plugins/check_nrpe ]; then
  cp /usr/lib64/nagios/plugins/check_nrpe /usr/local/nagios/libexec/
fi
```

---

## 3. NRPE Daemon & Custom Disk Check (`*.74.174` Client -> `*.74.73` Server)

### A. On Linux Client (`*.74.174`) — Install NRPE Daemon & `disk_check.sh`

Replace `<NAGIOS_SERVER_IP>` with your full Nagios server IP (ending in `.74.73`) before running:

```bash
yum install -y epel-release gcc glibc make autoconf automake openssl-devel wget tar nagios-plugins-disk || \
  yum install -y epel-release gcc glibc make autoconf automake openssl-devel wget tar

mkdir -p /usr/lib64/nagios/plugins /usr/local/nagios/etc

cat << 'EOF' > /usr/lib64/nagios/plugins/disk_check.sh
#!/bin/bash
used_space=$(df -h / | grep -v Filesystem | awk '{print $5}' | sed 's/%//g')
case "$used_space" in
[1-84]*)
  echo "OK - ${used_space}% of disk space used."
  exit 0
  ;;
[85]*)
  echo "WARNING - ${used_space}% of disk space used."
  exit 1
  ;;
[86-100]*)
  echo "CRITICAL - ${used_space}% of disk space used."
  exit 2
  ;;
*)
  echo "UNKNOWN - ${used_space}% of disk space used."
  exit 3
  ;;
esac
EOF

chmod +x /usr/lib64/nagios/plugins/disk_check.sh

cd /tmp
wget --no-check-certificate -O nrpe.tar.gz https://github.com/NagiosEnterprises/nrpe/archive/refs/tags/nrpe-4.1.0.tar.gz
tar xzf nrpe.tar.gz
cd /tmp/nrpe-nrpe-4.1.0/

./configure --enable-command-args
make all
make install-groups-users
make install
make install-config
make install-init

id nrpe >/dev/null 2>&1 && chown nrpe:nrpe /usr/lib64/nagios/plugins/disk_check.sh

NRPE_CFG="/usr/local/nagios/etc/nrpe.cfg"
[ -f /etc/nagios/nrpe.cfg ] && NRPE_CFG="/etc/nagios/nrpe.cfg"

if [ -f "$NRPE_CFG" ]; then
  if grep -q "^allowed_hosts=" "$NRPE_CFG"; then
    sed -i "s/^allowed_hosts=.*/allowed_hosts=127.0.0.1,::1,<NAGIOS_SERVER_IP>/" "$NRPE_CFG"
  else
    printf "allowed_hosts=127.0.0.1,::1,<NAGIOS_SERVER_IP>\n" >> "$NRPE_CFG"
  fi
else
  printf "allowed_hosts=127.0.0.1,::1,<NAGIOS_SERVER_IP>\n" > "$NRPE_CFG"
fi

grep -qxF "command[diskcheck_script]=/usr/lib64/nagios/plugins/disk_check.sh" "$NRPE_CFG" || \
  echo "command[diskcheck_script]=/usr/lib64/nagios/plugins/disk_check.sh" >> "$NRPE_CFG"

if systemctl is-active --quiet firewalld; then
  firewall-cmd --zone=public --add-port=5666/tcp --permanent
  firewall-cmd --reload
fi

systemctl daemon-reload
systemctl enable --now nrpe
systemctl status nrpe --no-pager
/usr/lib64/nagios/plugins/disk_check.sh
```

### B. On Nagios Server (`*.74.73`) — Configure NRPE Command & Client Host/Service

Replace `<LINUX_CLIENT_IP>` with your full Linux client IP (ending in `.74.174`) before running:

```bash
mkdir -p /usr/local/nagios/etc/objects /usr/local/nagios/etc/servers

COMMANDS_CFG="/usr/local/nagios/etc/objects/commands.cfg"
[ -f "$COMMANDS_CFG" ] || touch "$COMMANDS_CFG"

grep -qxF "    command_name    diskcheck_script" "$COMMANDS_CFG" || cat << 'EOF' >> "$COMMANDS_CFG"

define command {
    command_name    diskcheck_script
    command_line    $USER1$/check_nrpe -H $HOSTADDRESS$ -c diskcheck_script
}
EOF

cat << 'EOF' > /usr/local/nagios/etc/servers/client.cfg
define host {
    use                     linux-server
    host_name               centos7.client1
    alias                   Linux NRPE Client
    address                 <LINUX_CLIENT_IP>
}

define service {
    use                     generic-service
    host_name               centos7.client1
    service_description     Custom Disk Checker Bash Script
    check_command           diskcheck_script
}
EOF

# Ensure nagios.cfg includes /usr/local/nagios/etc/servers/
grep -qxF "cfg_dir=/usr/local/nagios/etc/servers" /usr/local/nagios/etc/nagios.cfg || \
  echo "cfg_dir=/usr/local/nagios/etc/servers" >> /usr/local/nagios/etc/nagios.cfg

/usr/local/nagios/libexec/check_nrpe -H <LINUX_CLIENT_IP> -c diskcheck_script || true
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```

---

## 4. Windows Host Monitoring via NCPA (On Nagios Server `*.74.73`)

### On Windows Host
1. Download NCPA from `www.nagios.org/ncpa`.
2. Install `vcredist86.exe` if needed, run the NCPA installer, ensure TCP port `5693` is allowed in Windows Firewall, and save your API token.

### On Nagios Server (`*.74.73`) — Install `check_ncpa.py`

```bash
mkdir -p /nagcore /usr/local/nagios/libexec /usr/local/nagios/etc/objects /usr/local/nagios/etc/servers
cd /nagcore
wget -O check_ncpa.tar.gz https://assets.nagios.com/downloads/ncpa/check_ncpa.tar.gz
tar xvf check_ncpa.tar.gz
mv check_ncpa.py /usr/local/nagios/libexec/
chown nagios:nagios /usr/local/nagios/libexec/check_ncpa.py
chmod 775 /usr/local/nagios/libexec/check_ncpa.py
/usr/local/nagios/libexec/check_ncpa.py -V
```

### On Nagios Server (`*.74.73`) — Add Command, Host & Services

Replace `<WINDOWS_HOST_IP>` and `<YOUR_TOKEN>` before running:

```bash
COMMANDS_CFG="/usr/local/nagios/etc/objects/commands.cfg"
[ -f "$COMMANDS_CFG" ] || touch "$COMMANDS_CFG"

grep -qxF "    command_name    check_ncpa" "$COMMANDS_CFG" || cat << 'EOF' >> "$COMMANDS_CFG"

define command {
    command_name    check_ncpa
    command_line    $USER1$/check_ncpa.py -H $HOSTADDRESS$ $ARG1$
}
EOF

cat << 'EOF' > /usr/local/nagios/etc/servers/win2008srv1.client.cfg
define host {
    host_name               Win2008srv1
    address                 <WINDOWS_HOST_IP>
    check_command           check_ncpa!-t '<YOUR_TOKEN>' -P 5693 -M system/agent_version
    max_check_attempts      5
    check_interval          5
    retry_interval          1
    check_period            24x7
    contacts                nagiosadmin
    notification_interval   60
    notification_period     24x7
    notifications_enabled   1
    icon_image              ncpa.png
    statusmap_image         ncpa.png
    register                1
}

define service {
    host_name               Win2008srv1
    service_description     CPU Usage
    check_command           check_ncpa!-t '<YOUR_TOKEN>' -P 5693 -M cpu/percent -w 20 -c 40 -q 'aggregate=avg'
    max_check_attempts      5
    check_interval          5
    retry_interval          1
    check_period            24x7
    notification_interval   60
    notification_period     24x7
    contacts                nagiosadmin
    register                1
}

define service {
    host_name               Win2008srv1
    service_description     Memory Usage
    check_command           check_ncpa!-t '<YOUR_TOKEN>' -P 5693 -M memory/virtual -w 50 -c 80 -u G
    max_check_attempts      5
    check_interval          5
    retry_interval          1
    check_period            24x7
    notification_interval   60
    notification_period     24x7
    contacts                nagiosadmin
    register                1
}

define service {
    host_name               Win2008srv1
    service_description     Process Count
    check_command           check_ncpa!-t '<YOUR_TOKEN>' -P 5693 -M processes -w 150 -c 200
    max_check_attempts      5
    check_interval          5
    retry_interval          1
    check_period            24x7
    notification_interval   60
    notification_period     24x7
    contacts                nagiosadmin
    register                1
}
EOF

grep -qxF "cfg_dir=/usr/local/nagios/etc/servers" /usr/local/nagios/etc/nagios.cfg || \
  echo "cfg_dir=/usr/local/nagios/etc/servers" >> /usr/local/nagios/etc/nagios.cfg

/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```

---

## 5. Email Notifications (On Nagios Server `*.74.73`)

Follow the email setup guide at [Bobcares: Nagios Email Notification Configuration](https://bobcares.com/blog/nagios-email-notification-configuration/), then verify and reload Nagios:

```bash
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```
