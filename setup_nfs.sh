set -e

apt-get install -y nfs-server nfs-utils

mkdir /raid/nfs
chmod 777 /raid/nfs

echo "/raid/nfs 10.10.200.0/24(rw,no_root_squash)" >> /etc/exports

systemctl enable --now nfs-server
