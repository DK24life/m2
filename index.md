---
layout: default
title: Module 2
---
Настройка выполняется с BR-CLI
## ISP
```bash
ssh root@172.16.2.1
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/isp-chrony.sh | bash

curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/isp-setup_nginx.sh | bash

curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/isp-setup_auth.sh | bash
```

## HQ-RTR
```text
ssh admin@10.10.10.1
conf t
#security none
#write memory
ip nat source static tcp 10.10.100.2 80 172.16.1.2 8080 
ip nat source static tcp 10.10.100.2 2026 172.16.1.2 2026
write memory
```

## BR-RTR
```text
ssh admin@10.10.10.2
conf t
#security none
#write memory

ip nat source static tcp 10.20.20.2 8080 172.16.2.2 8080
ip nat source static tcp 10.20.20.2 2026 172.16.2.2 2026

show ip nat translations (check)

ntp server 172.16.2.1
write memory
show ntp status
```

## HQ-SRV
```text
ssh -p 2026 root@10.10.100.2
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/setup_raid.sh | bash
lsblk (check)
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/setup_nfs.sh | bash
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/web-app.sh | bash
```

## BR-SRV
```bash
ssh -p 2026 root@10.20.20.2
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/br-srv-ansible.sh | bash
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/br-srv-docker.sh | bash
docker compose ps (docker compose down -v; docker compose up -d)
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/br-srv-samba.sh | bash
kinit Administrator@AU-TEAM.IRPO
klist
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/br-srv-samba2.sh | bash
```

## HQ-CLI
```bash
ssh root@10.10.200.2
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/hq-cli.sh | bash
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/hq-cli-samba1.sh | bash
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/hq-cli-samba2.sh | bash
cat << 'EOF' >> /etc/hosts
172.16.1.1      web.au-team.irpo
172.16.2.1      docker.au-team.irpo
EOF
cat /etc/hosts

Итоговые проверки в GUI
hquser1:P@ssw0rd
sudo id
sudo cat /etc/hosts
sudo grep '127.0.0.1' /etc/hosts
sudo su -
Домашний каталог > Переход > Адрес... > /mnt/nfs (create file)
HQ-SRV# ls /raid/nfs
Интернет > Yandex Browser > http://web.au-team.irpo, http://docker.au-team.irpo
```

## BR-CLI (c HQ-CLI)
```bash
ssh root@10.20.30.2
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/br-cli-samba1.sh | bash
bruser1:P@ssw0rd
```




<!--
<details>
<summary><b>Исходный код (<code>setup_raid.sh</code>) — нажмите, чтобы развернуть</b></summary>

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

</details>
-->
