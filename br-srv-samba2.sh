#!/bin/bash

# Создание групп безопасности
samba-tool group add hq
samba-tool group add br

# Создание пользователей для группы hq и добавление их в группу
for i in {1..5}; do
    samba-tool user add hquser$i P@ssw0rd
    samba-tool user setexpiry hquser$i --noexpiry
    samba-tool group addmembers "hq" hquser$i
done

# Создание пользователей для группы br и добавление их в группу
for i in {1..5}; do
    samba-tool user add bruser$i P@ssw0rd
    samba-tool user setexpiry bruser$i --noexpiry
    samba-tool group addmembers "br" bruser$i
done

# Вывод участников созданных групп
echo "=== Участники группы hq ==="
samba-tool group listmembers hq

echo "=== Участники группы br ==="
samba-tool group listmembers br
