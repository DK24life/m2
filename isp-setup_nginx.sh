#!/bin/bash

apt-get update
apt-get install -y nginx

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

# Увеличиваем размер корзины хеша для длинных доменных имен
sed -i '/http {/a \    server_names_hash_bucket_size 64;' /etc/nginx/nginx.conf

ln -sf /etc/nginx/sites-available.d/default.conf /etc/nginx/sites-enabled.d/default.conf

nginx -t
systemctl enable --now nginx


echo "Готово! Nginx успешно установлен и настроен."
