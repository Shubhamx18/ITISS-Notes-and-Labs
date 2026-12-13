# Nagios Core Setup & Monitoring Guide (Bridged Network)

- **Nagios Server IP:** `*.74.73` (e.g., `192.168.74.73` — verify full subnet before applying)
- **Nagios Linux Client IP:** `*.74.174` (e.g., `192.168.74.174` — verify full subnet before applying)
- **Network Mode:** Bridged

---

## 1. Install Nagios Core (Server `*.74.73`)

```bash
sed -i 's/SELINUX=.*/SELINUX=disabled/g' /etc/selinux/config
setenforce 0

yum install -y gcc glibc glibc-common wget unzip httpd php php-cli gd gd-devel openssl-devel net-snmp perl make gettext autoconf net-snmp-utils epel-release automake

cd /tmp
wget -O nagioscore.tar.gz https://assets.nagios.com/downloads/nagioscore/releases/nagios-4.5.14.tar.gz
tar xzf nagioscore.tar.gz
cd nagios-4.5.14/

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
firewall-cmd --zone=public --add-port=80/tcp
firewall-cmd --zone=public --add-port=80/tcp --permanent
htpasswd -c /usr/local/nagios/etc/htpasswd.users nagiosadmin
systemctl start httpd
```

### Verify Nagios Core

```bash
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```

---

## 2. Install Nagios Plugins & NRPE (Server `*.74.73`)

```bash
yum install -y make gettext automake autoconf wget openssl-devel net-snmp net-snmp-utils epel-release perl-Net-SNMP

cd /tmp
wget --no-check-certificate -O nagios-plugins.tar.gz https://github.com/nagios-plugins/nagios-plugins/archive/release-2.2.1.tar.gz
tar zxf nagios-plugins.tar.gz
cd /tmp/nagios-plugins-release-2.2.1/

./tools/setup
./configure
make
make install

yum install -y nagios-plugins-nrpe
cp /usr/lib64/nagios/plugins/check_nrpe /usr/local/nagios/libexec/
```

---

## 3. Custom Bash Script via NRPE (Linux Client `*.74.174` & Server `*.74.73`)

### On Linux Client (`*.74.174`)

Create `/usr/lib64/nagios/plugins/disk_check.sh` using `cat >`:

```bash
cat << 'EOF' > /usr/lib64/nagios/plugins/disk_check.sh
#!/bin/bash
used_space=$(df -h / | grep -v Filesystem | awk '{print $5}' | sed 's/%//g')
case $used_space in
[1-84]*)
  echo "OK - $used_space% of disk space used."
  exit 0
  ;;
[85]*)
  echo "WARNING - $used_space% of disk space used."
  exit 1
  ;;
[86-100]*)
  echo "CRITICAL - $used_space% of disk space used."
  exit 2
  ;;
*)
  echo "UNKNOWN - $used_space% of disk space used."
  exit 3
  ;;
esac
EOF

chmod +x /usr/lib64/nagios/plugins/disk_check.sh
```

Append the NRPE command definition to `/etc/nagios/nrpe.cfg` using `cat >>` (make sure the Nagios server IP `*.74.73` is also included in `allowed_hosts` inside `/etc/nagios/nrpe.cfg`):

```bash
cat << 'EOF' >> /etc/nagios/nrpe.cfg
command[diskcheck_script]=/usr/lib64/nagios/plugins/disk_check.sh
EOF

systemctl restart nrpe
```

### On Nagios Server (`*.74.73`)

Append the command definition using `cat >>` (adjust `/etc/nagios/objects/commands.cfg` vs `/usr/local/nagios/etc/objects/commands.cfg` to match your installation path):

```bash
cat << 'EOF' >> /etc/nagios/objects/commands.cfg

define command {
    command_name    diskcheck_script
    command_line    $USER1$/check_nrpe -H $HOSTADDRESS$ -c diskcheck_script
}
EOF
```

Write the client service definition using `cat >`:

```bash
mkdir -p /etc/nagios/servers
cat << 'EOF' > /etc/nagios/servers/client.cfg
define service {
    use                     generic-service
    host_name               centos7.client1
    service_description     Custom Disk Checker Bash Script
    check_command           diskcheck_script
}
EOF
```

Validate configuration and restart Nagios:

```bash
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```

---

## 4. Monitor Windows Server with NCPA

### Windows Host Installation

1. Download the NCPA agent for Windows from `www.nagios.org/ncpa`.
2. Install `vcredist86.exe` if needed, run the installer, and note down your API token.

### Nagios Server Configuration (`*.74.73`)

Install `check_ncpa.py`:

```bash
mkdir -p /nagcore && cd /nagcore
wget https://assets.nagios.com/downloads/ncpa/check_ncpa.tar.gz
tar xvf check_ncpa.tar.gz
mv check_ncpa.py /usr/local/nagios/libexec/
chown nagios:nagios /usr/local/nagios/libexec/check_ncpa.py
chmod 775 /usr/local/nagios/libexec/check_ncpa.py
/usr/local/nagios/libexec/check_ncpa.py -V
```

Append the `check_ncpa` command definition using `cat >>`:

```bash
cat << 'EOF' >> /usr/local/nagios/etc/objects/commands.cfg

define command {
    command_name    check_ncpa
    command_line    $USER1$/check_ncpa.py -H $HOSTADDRESS$ $ARG1$
}
EOF
```

Create the Windows host and service configuration file using `cat >` (replace `<WIN_SRV_IP>` and `<MYTOKEN>` with your actual values):

```bash
mkdir -p /usr/local/nagios/etc/servers
cat << 'EOF' > /usr/local/nagios/etc/servers/win2008srv1.client.cfg
define host {
    host_name               Win2008srv1
    address                 <WIN_SRV_IP>
    check_command           check_ncpa!-t '<MYTOKEN>' -P 5693 -M system/agent_version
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
    check_command           check_ncpa!-t '<MYTOKEN>' -P 5693 -M cpu/percent -w 20 -c 40 -q 'aggregate=avg'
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
    check_command           check_ncpa!-t '<MYTOKEN>' -P 5693 -M memory/virtual -w 50 -c 80 -u G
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
    check_command           check_ncpa!-t '<MYTOKEN>' -P 5693 -M processes -w 150 -c 200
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
```

Validate configuration and restart Nagios:

```bash
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```

---

## 5. Email Notification Configuration

Configure email alerts on the Nagios server (`*.74.73`) using `https://bobcares.com/blog/nagios-email-notification-configuration/`, then run:

```bash
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```
