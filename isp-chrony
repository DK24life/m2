set -e

sed -i 's|^pool pool\.ntp\.org iburst$|#pool pool.ntp.org iburst\nserver ntp5.ntp-servers.net iburst prefer minstratum 4\nlocal stratum 5\nallow 0.0.0.0/0|' /etc/chrony.conf

systemctl restart chronyd
