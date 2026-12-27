#!/bin/bash

# Выход при любой ошибке
set -e

echo "1. Обновление кэша пакетов и установка nginx..."
apt-get update
apt-get install -y nginx

echo "2. Настройка конфигурации реверсивного прокси..."
mkdir -p /etc/nginx/sites-available.d /etc/nginx/sites-enabled.d

cat << 'EOF' > /etc/nginx/sites-available.d/default.conf
server {
    listen 80;
    server_name web.au-team.irpo;

    location / {
        proxy_pass http://172.16.1.2:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}

server {
    listen 80;
    server_name docker.au-team.irpo;

    location / {
        proxy_pass http://172.16.2.2:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

echo "3. Создание символической ссылки..."
ln -sf /etc/nginx/sites-available.d/default.conf /etc/nginx/sites-enabled.d/default.conf

echo "4. Проверка синтаксиса конфигурации nginx..."
nginx -t

echo "5. Запуск и включение службы nginx в автозагрузку..."
systemctl enable --now nginx

echo "Готово! Nginx успешно установлен и настроен."
