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
```bash
ssh admin@10.10.10.1
conf t
ip nat source static tcp 10.10.100.2 80 172.16.1.2 8080 
ip nat source static tcp 10.10.100.2 2026 172.16.1.2 2026
write memory
```

## BR-RTR
```bash
ssh admin@10.10.10.2
conf t
ip nat source static tcp 10.20.20.2 8080 172.16.2.2 8080
ip nat source static tcp 10.20.20.2 2026 172.16.2.2 2026
ntp server 172.16.2.1
write memory
show ntp status
```

## HQ-SRV
```bash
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
curl -sSL https://raw.githubusercontent.com/DK24life/m2/refs/heads/main/br-srv-samba.sh | bash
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

## Может пригодиться
```text
show ip nat translations (check)
docker compose ps (docker compose down -v; docker compose up -d)
kinit Administrator@AU-TEAM.IRPO
klist
```
</details>
-->
