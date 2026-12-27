#!/bin/bash

# Выход при любой ошибке
set -e

CONF_FILE="/etc/nginx/sites-available.d/default.conf"
HTPASSWD_FILE="/etc/nginx/.htpasswd"
USER="WEB"
PASS='P@ssw0rd'

# 1. Установка apache2-utils (включает утилиту htpasswd)
apt-get update
apt-get install -y apache2-utils

# 2. Создание файла .htpasswd и добавление пользователя в неинтерактивном режиме (-b)
htpasswd -cb "$HTPASSWD_FILE" "$USER" "$PASS"

# 3. Добавление директив auth_basic в блок location / для домена web.au-team.irpo
if grep -q "auth_basic_user_file" "$CONF_FILE"; then
    echo "Настройки аутентификации уже присутствуют в $CONF_FILE"
else
    # Находим блок server с web.au-team.irpo и вставляем строки после proxy_set_header X-Forwarded-Proto $scheme;
    sed -i '/server_name web\.au-team\.irpo;/,/}/ {
        /proxy_set_header X-Forwarded-Proto \$scheme;/a \        auth_basic "Restricked area";\n        auth_basic_user_file /etc/nginx/.htpasswd;
    }' "$CONF_FILE"
fi

# 4. Проверка синтаксиса конфигурации и перезапуск nginx
nginx -t
systemctl restart nginx

echo "Web-аутентификация успешно настроена!"
