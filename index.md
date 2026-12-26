---
layout: default
title: Автоматическая настройка RAID 0 в Linux
---

# Автоматическая настройка RAID 0 (`/dev/md0`)

Этот Bash-скрипт полностью автоматизирует создание программного массива **RAID 0** (чередование) из двух блочных устройств, форматирование в `ext4` и настройку автоматического монтирования при загрузке системы.

> ⚠️ **Внимание:** Все данные на дисках `/dev/vdb` и `/dev/vdc` будут безвозвратно удалены. Перед запуском убедитесь, что имена дисков в вашей системе совпадают.

## Быстрый запуск

Выполните следующую команду в терминале от имени пользователя с правами `sudo`:

```bash
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/setup_raid.sh | sudo bash
```

## Что делает скрипт

1. **Проверяет права доступа** — завершает работу, если скрипт запущен не от имени `root`.
2. **Устанавливает `mdadm`** — обновляет списки пакетов `apt` и устанавливает утилиту управления RAID без интерактивных запросов.
3. **Собирает RAID 0** — объединяет диски `/dev/vdb` и `/dev/vdc` в массив `/dev/md0`.
4. **Сохраняет конфигурацию** — записывает параметры массива в `/etc/mdadm/mdadm.conf` и обновляет `initramfs`, чтобы система видела массив при перезагрузке.
5. **Создает файловую систему** — форматирует `/dev/md0` в `ext4`.
6. **Настраивает автомонтирование** — создает директорию `/raid`, добавляет запись в `/etc/fstab` (с проверкой на дубликаты) и монтирует раздел.

## Исходный код (`setup_raid.sh`)

```bash
#!/bin/bash
set -e

# Проверка запуска от root
if [[ \$EUID -ne 0 ]]; then
   echo "Ошибка: запустите скрипт от имени root (через sudo)"
   exit 1
fi

# 1. Обновление репозиториев и установка mdadm
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y mdadm

# 2. Создание RAID 0 массива /dev/md0 из /dev/vdb и /dev/vdc
mdadm --create --verbose /dev/md0 -l 0 -n 2 /dev/vdb /dev/vdc

# 3. Сохранение конфигурации массива и обновление initramfs
mkdir -p /etc/mdadm
if ! grep -q "ARRAY /dev/md0" /etc/mdadm/mdadm.conf 2>/dev/null; then
    mdadm --detail --scan >> /etc/mdadm/mdadm.conf
fi
update-initramfs -u

# 4. Создание файловой системы ext4
mkfs.ext4 -F /dev/md0

# 5. Создание директории для монтирования
mkdir -p /raid

# 6. Добавление записи в /etc/fstab (если её ещё нет)
if ! grep -q "^/dev/md0[[:space:]]" /etc/fstab; then
    echo "/dev/md0 /raid ext4 defaults 0 0" >> /etc/fstab
fi

# 7. Применение настроек монтирования
mount -av
```
