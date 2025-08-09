#!/bin/bash

# ========= Biến tùy chỉnh ========= #
LOGSTASH_HOST="192.168.73.161"
LOGSTASH_PORT="5044"
FB_YML="/etc/filebeat/filebeat.yml"

echo "[1/5] Thêm GPG key và repo Elastic..."
wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | apt-key add -
echo "deb https://artifacts.elastic.co/packages/7.x/apt stable main" | tee /etc/apt/sources.list.d/elastic-7.x.list

echo "[2/5] Cài đặt Filebeat..."
apt update
apt install -y filebeat

echo "[3/5] Sao lưu cấu hình gốc..."
cp ${FB_YML} ${FB_YML}.bak.$(date +%F_%T)

echo "[4/5] Ghi đè cấu hình mới vào filebeat.yml..."
cat <<EOF > ${FB_YML}
filebeat.inputs:
- type: log
  enabled: true
  paths:
    - /var/log/nginx/access.log
  fields:
    type: nginx-access

- type: log
  enabled: true
  paths:
    - /var/log/nginx/error.log
  fields:
    type: nginx-error

output.logstash:
  hosts: ["${LOGSTASH_HOST}:${LOGSTASH_PORT}"]
EOF

echo "[5/5] Khởi động Filebeat..."
systemctl daemon-reexec
systemctl enable --now filebeat

echo "✅ Filebeat đã được cài và kết nối tới Logstash (${LOGSTASH_HOST}:${LOGSTASH_PORT})!"
