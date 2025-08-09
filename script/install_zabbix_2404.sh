#!/bin/bash
set -e

echo "======================================="
echo "   CÀI ĐẶT ZABBIX SERVER 7.0 LTS       "
echo "======================================="

# 1. Cài đặt Zabbix repository
echo "[1/9] Cài đặt Zabbix repository 7.0 LTS..."
wget https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_7.0-1+ubuntu24.04_all.deb || { echo "Lỗi khi tải repository Zabbix"; exit 1; }
sudo dpkg -i zabbix-release_7.0-1+ubuntu24.04_all.deb
sudo apt update -y

# 2. Cài đặt các gói phụ thuộc
echo "[2/9] Cài đặt các gói phụ thuộc..."
sudo apt install -y software-properties-common
sudo add-apt-repository -y ppa:ondrej/php
sudo apt update -y

# 3. Cài đặt Zabbix Server, Frontend và Agent với PHP 8.3
echo "[3/9] Cài đặt các gói Zabbix..."
sudo apt install -y zabbix-server-mysql zabbix-frontend-php zabbix-apache-conf zabbix-sql-scripts zabbix-agent \
    php8.3 php8.3-mysql php8.3-gd php8.3-xml php8.3-mbstring php8.3-bcmath php8.3-ldap

# 4. Cài đặt MariaDB
echo "[4/9] Cài đặt MariaDB server..."
sudo apt install -y mariadb-server

# 5. Thiết lập bảo mật MariaDB
echo "[5/9] Thiết lập bảo mật MariaDB..."
if ! sudo mysql -uroot -e "SELECT 1" &>/dev/null; then
    echo "Đặt mật khẩu root cho MariaDB..."
    sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY 'zabbix';"
else
    echo "MariaDB đã có mật khẩu root, bỏ qua bước đặt mật khẩu"
fi

# 6. Tạo database và user cho Zabbix
echo "[6/9] Thiết lập database Zabbix..."
sudo mysql -uroot -pzabbix -e "CREATE DATABASE IF NOT EXISTS zabbix CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;" || echo "Cảnh báo: Không thể tạo database zabbix"
sudo mysql -uroot -pzabbix -e "CREATE USER IF NOT EXISTS 'zabbix'@'localhost' IDENTIFIED BY 'zabbix';" || echo "Cảnh báo: Không thể tạo user zabbix"
sudo mysql -uroot -pzabbix -e "GRANT ALL PRIVILEGES ON zabbix.* TO 'zabbix'@'localhost';"
sudo mysql -uroot -pzabbix -e "FLUSH PRIVILEGES;"
sudo mysql -uroot -pzabbix -e "SET GLOBAL log_bin_trust_function_creators = 1;"

# 7. Import schema database nếu database chưa có dữ liệu
if ! sudo mysql -uroot -pzabbix -e "USE zabbix; SHOW TABLES LIKE 'users';" | grep -q users; then
    echo "Import schema database..."
    sudo zcat /usr/share/zabbix-sql-scripts/mysql/server.sql.gz | mysql --default-character-set=utf8mb4 -uzabbix -pzabbix zabbix || echo "Cảnh báo: Có thể đã có lỗi khi import schema"
else
    echo "Database zabbix đã có dữ liệu, bỏ qua import schema"
fi

# 8. Cấu hình Zabbix Server
echo "[8/9] Cấu hình Zabbix Server..."
sudo sed -i -E "s/^(#\s*)?DBHost=.*/DBHost=localhost/" /etc/zabbix/zabbix_server.conf
sudo sed -i -E "s/^(#\s*)?DBName=.*/DBName=zabbix/" /etc/zabbix/zabbix_server.conf
sudo sed -i -E "s/^(#\s*)?DBUser=.*/DBUser=zabbix/" /etc/zabbix/zabbix_server.conf
sudo sed -i -E "s/^(#\s*)?DBPassword=.*/DBPassword=zabbix/" /etc/zabbix/zabbix_server.conf
# Cấu hình timezone cho Apache
sudo sed -i "s|; php_value date.timezone.*|php_value date.timezone Asia/Ho_Chi_Minh|" /etc/apache2/conf-available/zabbix.conf

# 9. Tạo service cho Zabbix Agent nếu cần
echo "[9/9] Tạo file service cho Zabbix Agent..."
cat <<EOF | sudo tee /usr/lib/systemd/system/zabbix-agent.service > /dev/null
[Unit]
Description=Zabbix Agent
After=syslog.target
After=network.target

[Service]
Environment="CONFFILE=/etc/zabbix/zabbix_agentd.conf"
EnvironmentFile=-/etc/default/zabbix-agent
Type=forking
Restart=on-failure
PIDFile=/run/zabbix/zabbix_agentd.pid
KillMode=control-group
ExecStart=/usr/sbin/zabbix_agentd -c \$CONFFILE
ExecStop=/bin/sh -c '[ -n "\$1" ] && kill -s TERM "\$1"' -- "\$MAINPID"
RestartSec=10s
User=zabbix
Group=zabbix

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd và khởi động dịch vụ
echo "Khởi động các dịch vụ..."
sudo systemctl daemon-reload
sudo systemctl restart mariadb
sudo systemctl restart zabbix-server zabbix-agent apache2
sudo systemctl enable zabbix-server zabbix-agent apache2

# Kiểm tra trạng thái dịch vụ
echo "Kiểm tra trạng thái dịch vụ:"
sudo systemctl status zabbix-server --no-pager || true
sudo systemctl status zabbix-agent --no-pager || true
sudo systemctl status apache2 --no-pager || true

# Cấu hình firewall
echo "Cấu hình firewall..."
sudo ufw allow 10051/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable

echo "======================================="
echo " Cài đặt Zabbix Server hoàn tất!"
echo "======================================="
