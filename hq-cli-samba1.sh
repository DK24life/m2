#!/bin/bash
set -e

# === ПЕРЕМЕННЫЕ (проверьте перед запуском) ===
IFACE="ens3"               # Имя сетевого интерфейса (уточните через ip a)
IP_ADDR="10.10.200.2/28"  # IP-адрес HQ-CLI из методички
GATEWAY="10.10.200.1"     # Шлюз по умолчанию
DNS_IP="10.20.20.2"        # IP-адрес DNS-сервера (BR-SRV)

DOMAIN="au-team.irpo"
ADMIN_USER="Administrator"
ADMIN_PASS="P@ssw0rd"

echo "1. Настройка статической сети (etcnet)..."
mkdir -p /etc/net/ifaces/$IFACE
cat <<EOF > /etc/net/ifaces/$IFACE/options
TYPE=eth
BOOTPROTO=static
DISABLED=no
NM_CONTROLLED=no
EOF

echo "$IP_ADDR" > /etc/net/ifaces/$IFACE/ipv4address
echo "default via $GATEWAY" > /etc/net/ifaces/$IFACE/ipv4route
echo "nameserver $DNS_IP" > /etc/net/ifaces/$IFACE/resolv.conf

systemctl restart network
sleep 5

echo "2. Проверка разрешения имени домена..."
host $DOMAIN

echo "3. Установка пакетов для работы с доменом и ролями..."
apt-get update
apt-get install -y task-auth-ad-sssd libnss-role

echo "4. Ввод машины в домен Active Directory (SSSD)..."
# CLI-команда, выполняющая то же самое, что и ЦУС -> Аутентификация
system-auth write ad "$DOMAIN" "hq-cli" "WORKGROUP" "$ADMIN_USER" "$ADMIN_PASS"

echo "Настройка завершена. Перезагрузите систему (reboot) и запустите hq-cli-samba2.sh"
