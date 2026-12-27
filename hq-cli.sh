set -e
apt-get update
apt-get install -y yandex-browser-stable nfs-clients nfs-utils
mkdir /mnt/nfs
chmod 777 /mnt/nfs


sed -i 's|^pool pool\.ntp\.org iburst$|#pool pool.ntp.org iburst\nserver 172.16.1.1 iburst|' /etc/chrony.conf
systemctl restart chronyd
sleep 3
chronyc sources
