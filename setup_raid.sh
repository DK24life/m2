#!/bin/bash
set -e

# Проверка запуска от root
if [[ $EUID -ne 0 ]]; then
   echo "Ошибка: запустите скрипт от имени root (через sudo)"
   exit 1
fi

# 1. Обновление репозиториев и установка mdadm
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y mdadm

# 2. Создание RAID 0 массива /dev/md0 из /dev/vdb и /dev/vdc
mdadm --create --verbose /dev/md0 -l 0 -n 2 /dev/vdb /dev/vdc

# 3. Создание файловой системы ext4
mkfs.ext4 -F /dev/md0

# 4. Создание директории для монтирования
mkdir -p /raid

# 5. Добавление записи в /etc/fstab (если её ещё нет)
if ! grep -q "^/dev/md0[[:space:]]" /etc/fstab; then
    echo "/dev/md0 /raid ext4 defaults 0 0" >> /etc/fstab
fi

# 6. Применение настроек монтирования
mount -av
