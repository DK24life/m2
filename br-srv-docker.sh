#!/bin/bash
set -e

apt-get update
apt-get install -y docker-engine docker-compose-v2

systemctl enable --now docker.service

mount /dev/sr0 /mnt/
docker load < /mnt/docker/site_latest.tar
docker load < /mnt/docker/mariadb_latest.tar

cat << 'EOF' > compose.yaml
services:
  database:
    container_name: db
    image: mariadb:latest
    restart: always
    ports:
      - "3306:3306"
    environment:
      MARIADB_USER: maria
      MARIADB_PASSWORD: P@ssw0rd
      MARIADB_DATABASE: mariadb
      MARIADB_ROOT_PASSWORD: P@ssw0rd

  app:
    container_name: testapp
    image: site:latest
    restart: always
    ports:
      - "8080:8000"
    environment:
      DB_HOST: "database"
      DB_PORT: "3306"
      DB_NAME: mariadb
      DB_USER: maria
      DB_PASS: P@ssw0rd
      DB_TYPE: maria
    depends_on:
      - database
EOF

docker compose up -d
docker compose ps
