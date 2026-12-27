#!/bin/bash
set -e

echo "1. Включение модуля libnss-role..."
control libnss-role enabled

echo "2. Связывание доменной группы hq с локальной группой wheel..."
roleadd hq wheel

echo "3. Настройка прав sudo (только команды cat, grep, id)..."
# Закомментируем стандартное правило для wheel в основном /etc/sudoers, если оно было активно
sed -i 's/^%wheel/# %wheel/g' /etc/sudoers
sed -i 's/^WHEEL_USERS/# WHEEL_USERS/g' /etc/sudoers

# Создаём отдельное правило в /etc/sudoers.d/
cat <<EOF > /etc/sudoers.d/hq-wheel
Cmnd_Alias SHELLCMD = /bin/cat, /bin/grep, /usr/bin/id
%wheel ALL=(ALL:ALL) SHELLCMD
EOF

chmod 0440 /etc/sudoers.d/hq-wheel

# Проверка синтаксиса sudoers
visudo -c

echo "Все настройки успешно применены!"
