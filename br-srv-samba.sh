#!/bin/bash

# Прерывать выполнение скрипта при любой ошибке
set -e

# === ПАРАМЕТРЫ ДОМЕНА (из скриншота) ===
REALM="AU-TEAM.IRPO"
DOMAIN="AU-TEAM"
DNS_FORWARDER="192.168.100.2"
ADMIN_PASS="P@ssw0rd"

echo "[1/7] Обновление списка пакетов и установка Samba DC..."
apt-get update && apt-get install -y task-samba-dc bind-utils

echo "[2/7] Остановка и отключение конфликтующих служб..."
for service in smb nmb krb5kdc slapd bind; do
    systemctl disable --now "$service" 2>/dev/null || true
done

echo "[3/7] Очистка старых конфигураций и кэша Samba..."
rm -f /etc/samba/smb.conf
rm -rf /var/lib/samba
rm -rf /var/cache/samba
mkdir -p /var/lib/samba/sysvol

echo "[4/7] Развертывание домена (Provisioning)..."
samba-tool domain provision \
    --use-rfc2307 \
    --realm="$REALM" \
    --domain="$DOMAIN" \
    --server-role=dc \
    --dns-backend=SAMBA_INTERNAL \
    --option="dns forwarder = $DNS_FORWARDER" \
    --adminpass="$ADMIN_PASS"

echo "[5/7] Настройка Kerberos и запуск службы Samba..."
cp /var/lib/samba/private/krb5.conf /etc/krb5.conf
systemctl enable --now samba

echo "[6/7] Проверка и настройка /etc/resolv.conf..."
if ! grep -qE "^nameserver\s+127\.0\.0\.1" /etc/resolv.conf; then
    # Добавляем nameserver 127.0.0.1 в самое начало файла
    sed -i '1i nameserver 127.0.0.1' /etc/resolv.conf
    echo "Добавлена запись nameserver 127.0.0.1 в /etc/resolv.conf"
else
    echo "Запись nameserver 127.0.0.1 уже присутствует."
fi

# Небольшая пауза для полной инициализации службы
sleep 3

echo "[7/7] Проверка работоспособности контроллера домена..."
echo "--- Информация о домене ---"
samba-tool domain info 127.0.0.1

echo "--- Проверка общих ресурсов SMB ---"
smbclient -L 127.0.0.1 -U "administrator%$ADMIN_PASS"

echo "Развертывание Samba DC успешно завершено!"
