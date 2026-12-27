set -e

apt-get install -y lamp-server
mount /dev/sr0 /mnt/
cp /mnt/web/index.php /var/www/html
cp /mnt/web/logo.png /var/www/html
systemctl enable --now mariadb
sleep 5
mariadb -u root <<EOF
CREATE DATABASE webdb;
CREATE USER 'web'@'localhost' IDENTIFIED BY 'P@ssw0rd';
GRANT ALL PRIVILEGES ON webdb.* TO 'web'@'localhost' WITH GRANT OPTION;
FLUSH PRIVILEGES;
EOF

mariadb -u web -pP@ssw0rd -D webdb < /mnt/web/dump.sql

mariadb -u root -D webdb -e "SHOW TABLES;"

sed -i 's/\$username = .*/$username = "web";/' /var/www/html/index.php
sed -i 's/\$password = .*/$password = "P@ssw0rd";/' /var/www/html/index.php
sed -i 's/\$dbname = .*/$dbname = "webdb";/' /var/www/html/index.php

systemctl enable --now httpd2
