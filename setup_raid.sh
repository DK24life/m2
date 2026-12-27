set -e

apt-get update
apt-get install -y mdadm

mdadm --create --verbose /dev/md0 -l 0 -n 2 /dev/vdb /dev/vdc

mkfs.ext4 -F /dev/md0

mkdir -p /raid

echo "/dev/md0 /raid ext4 defaults 0 0" >> /etc/fstab

mount -av

sed -i 's|^pool pool\.ntp\.org iburst$|#pool pool.ntp.org iburst\nserver 172.16.1.1 iburst|' /etc/chrony.conf

systemctl restart chronyd
sleep 6
chronyc sources
