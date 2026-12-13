# Nagios Core 4.5.14 – Master Setup Guide

* **Nagios Server:** CentOS (`<NAGIOS_SERVER_IP>`)
* **Nagios Client:** CentOS (`<CLIENT_IP>`)
* **User:** `root` (`sudo -i`)

---

## 1. Install Nagios Core 4.5.14 & Web UI
**`[Run on: Nagios Server]`**

```bash
sed -i 's/SELINUX=.*/SELINUX=disabled/g' /etc/selinux/config
setenforce 0

OS_MAJOR=$(. /etc/os-release; echo "${VERSION_ID%%.*}")
dnf install -y 'dnf-command(config-manager)' epel-release
if [ "$OS_MAJOR" = "8" ]; then
  dnf config-manager --set-enabled powertools
else
  dnf config-manager --set-enabled crb
fi

dnf install -y gcc glibc glibc-common make gettext automake autoconf wget unzip \
  openssl-devel net-snmp net-snmp-utils perl perl-Net-SNMP \
  httpd httpd-tools php php-cli gd gd-devel tar firewalld

cd /tmp
wget -O nagioscore.tar.gz https://assets.nagios.com/downloads/nagioscore/releases/nagios-4.5.14.tar.gz
tar xzf nagioscore.tar.gz
cd /tmp/nagios-4.5.14/

./configure --with-httpd-conf=/etc/httpd/conf.d
make all
make install-groups-users
usermod -a -G nagios apache
make install
make install-daemoninit
make install-commandmode
make install-config
make install-webconf

mkdir -p /usr/local/nagios/etc/servers
sed -i 's|^#cfg_dir=/usr/local/nagios/etc/servers|cfg_dir=/usr/local/nagios/etc/servers|' /usr/local/nagios/etc/nagios.cfg

htpasswd -c /usr/local/nagios/etc/htpasswd.users nagiosadmin

systemctl enable --now firewalld
firewall-cmd --zone=public --add-port=80/tcp
firewall-cmd --zone=public --add-port=80/tcp --permanent
systemctl enable --now httpd
```

* **Verification:** `rpm -q gd-devel httpd php` prints all three packages, and `systemctl is-active httpd` outputs `active`.

---

## 2. Install Nagios Plugins & `check_nrpe`
**`[Run on: Nagios Server]`**

```bash
cd /tmp
wget --no-check-certificate -O nagios-plugins.tar.gz https://github.com/nagios-plugins/nagios-plugins/archive/release-2.2.1.tar.gz
tar zxf nagios-plugins.tar.gz
cd /tmp/nagios-plugins-release-2.2.1/

./tools/setup
./configure
make
make install

dnf install -y nagios-plugins-nrpe
cp /usr/lib64/nagios/plugins/check_nrpe /usr/local/nagios/libexec/
chown nagios:nagios /usr/local/nagios/libexec/check_nrpe
chmod 755 /usr/local/nagios/libexec/check_nrpe

/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg | tail -n 6
systemctl enable --now nagios
```

* **Verification:** `ls /usr/local/nagios/libexec/check_ping /usr/local/nagios/libexec/check_nrpe` shows both binaries, and `nagios -v` reports `0` errors.

---

## 3. Custom Bash Script via NRPE (Linux Host)

### 3A. Create Disk Check Script & Configure NRPE
**`[Run on: Nagios Client]`**

```bash
dnf install -y epel-release nrpe nagios-plugins-disk firewalld
mkdir -p /usr/lib64/nagios/plugins

cat > /usr/lib64/nagios/plugins/disk_check.sh << 'EOF'
#!/bin/bash
used_space=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')

if ! [[ "$used_space" =~ ^[0-9]+$ ]]; then
  echo "UNKNOWN - $used_space% of disk space used."
  exit 3
elif [ "$used_space" -le 84 ]; then
  echo "OK - $used_space% of disk space used."
  exit 0
elif [ "$used_space" -eq 85 ]; then
  echo "WARNING - $used_space% of disk space used."
  exit 1
else
  echo "CRITICAL - $used_space% of disk space used."
  exit 2
fi
EOF

chmod +x /usr/lib64/nagios/plugins/disk_check.sh
/usr/lib64/nagios/plugins/disk_check.sh

# Replace <NAGIOS_SERVER_IP> with your Nagios Server IP
sed -i 's/^allowed_hosts=.*/allowed_hosts=127.0.0.1,::1,<NAGIOS_SERVER_IP>/' /etc/nagios/nrpe.cfg
grep -q '^command\[diskcheck_script\]' /etc/nagios/nrpe.cfg || \
  echo 'command[diskcheck_script]=/usr/lib64/nagios/plugins/disk_check.sh' >> /etc/nagios/nrpe.cfg

systemctl enable --now firewalld
firewall-cmd --permanent --add-port=5666/tcp
firewall-cmd --reload
systemctl enable --now nrpe
systemctl restart nrpe
```

* **Verification:** `/usr/lib64/nagios/plugins/disk_check.sh` prints `OK` / `WARNING` / `CRITICAL` and `systemctl is-active nrpe` outputs `active`.

### 3B. Register NRPE Command & Service
**`[Run on: Nagios Server]`**

```bash
grep -q 'command_name[[:space:]]*diskcheck_script$' /usr/local/nagios/etc/objects/commands.cfg || cat >> /usr/local/nagios/etc/objects/commands.cfg << 'EOF'

define command {
    command_name    diskcheck_script
    command_line    $USER1$/check_nrpe -H $HOSTADDRESS$ -c diskcheck_script
}
EOF

# Replace <CLIENT_IP> with your Nagios Client IP
cat > /usr/local/nagios/etc/servers/client.cfg << 'EOF'
define host {
    use                     linux-server
    host_name               centos.client
    alias                   centos.client
    address                 <CLIENT_IP>
    max_check_attempts      5
    check_interval          5
    retry_interval          1
    check_period            24x7
    contacts                nagiosadmin
    notification_interval   60
    notification_period     24x7
    notifications_enabled   1
    register                1
}

define service {
    use                     generic-service
    host_name               centos.client
    service_description     Custom Disk Checker Bash Script
    check_command           diskcheck_script
    contacts                nagiosadmin
}
EOF

chown nagios:nagios /usr/local/nagios/etc/servers/client.cfg
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg | tail -n 6
systemctl restart nagios
```

* **Verification:** `/usr/local/nagios/libexec/check_nrpe -H <CLIENT_IP> -c diskcheck_script` returns the disk check status, and `nagios -v` reports `0` errors.

---

## 4. Add Host via NCPA (`check_ncpa.py`)

### 4A. Install NCPA Agent on Host
**`[Run on: Nagios Client]`** *(for Linux host; on Windows, install NCPA + VC++ Redistributable from `https://www.nagios.org/ncpa`, note the token, and open TCP `5693` in Windows Firewall)*

```bash
rpm -Uvh https://repo.nagios.com/nagios/8/nagios-repo-8-2.el8.noarch.rpm
dnf install -y ncpa firewalld

# Replace mytoken with your NCPA community string
sed -i 's/^community_string *=.*/community_string = mytoken/' /usr/local/ncpa/etc/ncpa.cfg

systemctl enable --now firewalld
firewall-cmd --permanent --add-port=5693/tcp
firewall-cmd --reload
systemctl enable --now ncpa
systemctl restart ncpa
```

* **Verification:** `systemctl is-active ncpa` outputs `active`.

### 4B. Install `check_ncpa.py` & Define NCPA Host/Services
**`[Run on: Nagios Server]`**

```bash
mkdir -p /nagcore && cd /nagcore
wget -O check_ncpa.tar.gz https://assets.nagios.com/downloads/ncpa/check_ncpa.tar.gz
tar xvf check_ncpa.tar.gz
install -o nagios -g nagios -m 775 "$(find /nagcore -name check_ncpa.py | head -n 1)" /usr/local/nagios/libexec/check_ncpa.py
sed -i '1s|^#!.*|#!/usr/bin/env python3|' /usr/local/nagios/libexec/check_ncpa.py
/usr/local/nagios/libexec/check_ncpa.py -V

grep -q 'command_name[[:space:]]*check_ncpa$' /usr/local/nagios/etc/objects/commands.cfg || cat >> /usr/local/nagios/etc/objects/commands.cfg << 'EOF'

define command {
    command_name    check_ncpa
    command_line    $USER1$/check_ncpa.py -H $HOSTADDRESS$ $ARG1$
}
EOF

# Replace <CLIENT_IP> and mytoken with your actual values
cat > /usr/local/nagios/etc/servers/ncpa-host.cfg << 'EOF'
define host {
    use                     linux-server
    host_name               ncpa-client
    alias                   ncpa-client
    address                 <CLIENT_IP>
    check_command           check_ncpa!-t 'mytoken' -P 5693 -M system/agent_version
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
    use                     generic-service
    host_name               ncpa-client
    service_description     CPU Usage
    check_command           check_ncpa!-t 'mytoken' -P 5693 -M cpu/percent -w 20 -c 40 -q 'aggregate=avg'
    contacts                nagiosadmin
}

define service {
    use                     generic-service
    host_name               ncpa-client
    service_description     Memory Usage
    check_command           check_ncpa!-t 'mytoken' -P 5693 -M memory/virtual -w 50 -c 80 -u G
    contacts                nagiosadmin
}

define service {
    use                     generic-service
    host_name               ncpa-client
    service_description     Process Count
    check_command           check_ncpa!-t 'mytoken' -P 5693 -M processes -w 150 -c 200
    contacts                nagiosadmin
}
EOF

chown nagios:nagios /usr/local/nagios/etc/servers/ncpa-host.cfg
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg | tail -n 6
systemctl restart nagios
```

* **Verification:** `/usr/local/nagios/libexec/check_ncpa.py -H <CLIENT_IP> -t 'mytoken' -P 5693 -M system/agent_version` returns the NCPA agent version, and `nagios -v` reports `0` errors.

---

## 5. Email Notifications (Optional)
**`[Run on: Nagios Server]`**

Reference: <https://bobcares.com/blog/nagios-email-notification-configuration/>

```bash
dnf install -y postfix mailx cyrus-sasl-plain
systemctl enable --now postfix

postconf -e 'relayhost = [smtp.gmail.com]:587'
postconf -e 'smtp_use_tls = yes'
postconf -e 'smtp_tls_security_level = encrypt'
postconf -e 'smtp_tls_CAfile = /etc/pki/tls/certs/ca-bundle.crt'
postconf -e 'smtp_sasl_auth_enable = yes'
postconf -e 'smtp_sasl_security_options = noanonymous'
postconf -e 'smtp_sasl_password_maps = hash:/etc/postfix/sasl_passwd'

# Replace with your Gmail address, Gmail App Password, and recipient email
echo "[smtp.gmail.com]:587 your_gmail@gmail.com:YOUR_APP_PASSWORD" > /etc/postfix/sasl_passwd
chmod 600 /etc/postfix/sasl_passwd
postmap /etc/postfix/sasl_passwd
chmod 600 /etc/postfix/sasl_passwd.db
postfix check && systemctl restart postfix

ALERT_EMAIL="you@example.com"
sed -i -E "s/^([[:space:]]*email[[:space:]]+)[^[:space:];]+/\1${ALERT_EMAIL}/" /usr/local/nagios/etc/objects/contacts.cfg
sed -i -E "s/^admin_email=.*/admin_email=${ALERT_EMAIL}/" /usr/local/nagios/etc/nagios.cfg

/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg | tail -n 6
systemctl restart nagios
echo "Nagios test" | mail -s "Nagios test" "$ALERT_EMAIL"
```

* **Verification:** `tail -n 15 /var/log/maillog` shows `status=sent` for the test email.
