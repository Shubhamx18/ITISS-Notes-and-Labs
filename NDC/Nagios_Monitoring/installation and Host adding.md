# Nagios Core, NRPE & NCPA Runbook (Bridged Network)

* **Nagios Server IP:** `*.74.73` (replace `<NAGIOS_SERVER_IP>` with your full IP ending in `.74.73`)
* **Linux NRPE Client IP:** `*.74.174` (replace `<LINUX_CLIENT_IP>` with your full IP ending in `.74.174`)
* **Network Mode:** Bridged

## 1. Nagios Core Installation (`*.74.73`)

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
systemctl status nagios --no-pager
```

## 2. Nagios Plugins & NRPE Check Plugin (`*.74.73`)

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
mkdir -p /usr/local/nagios/libexec
cp /usr/lib64/nagios/plugins/check_nrpe /usr/local/nagios/libexec/
```

## 3. NRPE Daemon & Custom Disk Check (`*.74.174` Client -> `*.74.73` Server)

### On Linux Client (`*.74.174`)

Replace `<NAGIOS_SERVER_IP>` with the full IP address of your Nagios server (`*.74.73`) before running:

```bash
yum install -y epel-release nrpe nagios-plugins-disk
mkdir -p /usr/lib64/nagios/plugins /etc/nagios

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
id nrpe >/dev/null 2>&1 && chown nrpe:nrpe /usr/lib64/nagios/plugins/disk_check.sh

if [ -f /etc/nagios/nrpe.cfg ]; then
  sed -i "s/^allowed_hosts=.*/allowed_hosts=127.0.0.1,::1,<NAGIOS_SERVER_IP>/" /etc/nagios/nrpe.cfg
else
  printf "allowed_hosts=127.0.0.1,::1,<NAGIOS_SERVER_IP>\n" > /etc/nagios/nrpe.cfg
fi

grep -qxF "command[diskcheck_script]=/usr/lib64/nagios/plugins/disk_check.sh" /etc/nagios/nrpe.cfg || \
  echo "command[diskcheck_script]=/usr/lib64/nagios/plugins/disk_check.sh" >> /etc/nagios/nrpe.cfg

if systemctl is-active --quiet firewalld; then
  firewall-cmd --zone=public --add-port=5666/tcp --permanent
  firewall-cmd --reload
fi

systemctl enable --now nrpe
systemctl status nrpe --no-pager
```

### On Nagios Server (`*.74.73`)

Replace `<LINUX_CLIENT_IP>` with the full IP address of your Linux client (`*.74.174`) before running:

```bash
mkdir -p /etc/nagios/objects /etc/nagios/servers

cat << 'EOF' >> /etc/nagios/objects/commands.cfg

define command {
    command_name    diskcheck_script
    command_line    $USER1$/check_nrpe -H $HOSTADDRESS$ -c diskcheck_script
}
EOF

cat << 'EOF' > /etc/nagios/servers/client.cfg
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

/usr/local/nagios/libexec/check_nrpe -H <LINUX_CLIENT_IP> -c diskcheck_script
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```

## 4. Windows Host Monitoring via NCPA (`*.74.73`)

### On Windows Host

1. Download NCPA from `www.nagios.org/ncpa`.
2. Install `vcredist86.exe` if needed, run the NCPA installer, and record your API token.

### On Nagios Server (`*.74.73`)

```bash
mkdir -p /nagcore /usr/local/nagios/libexec /usr/local/nagios/etc/objects /usr/local/nagios/etc/servers
cd /nagcore
wget https://assets.nagios.com/downloads/ncpa/check_ncpa.tar.gz
tar xvf check_ncpa.tar.gz
mv check_ncpa.py /usr/local/nagios/libexec/
chown nagios:nagios /usr/local/nagios/libexec/check_ncpa.py
chmod 775 /usr/local/nagios/libexec/check_ncpa.py
/usr/local/nagios/libexec/check_ncpa.py -V
```

Replace `<WINDOWS_HOST_IP>` and `<YOUR_TOKEN>` before running:

```bash
cat << 'EOF' >> /usr/local/nagios/etc/objects/commands.cfg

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

/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```

## 5. Email Notifications

Configure mail delivery on `*.74.73` per `https://bobcares.com/blog/nagios-email-notification-configuration/`, then run:

```bash
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl restart nagios
```
