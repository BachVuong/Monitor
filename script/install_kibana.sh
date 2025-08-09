#!/bin/bash

# ========= Thông số tùy chỉnh ========= #
KIBANA_HOST="192.168.73.161"              # IP của máy chạy Kibana
ELASTIC_IP="192.168.73.160"               # IP Elasticsearch

# ========= Cài đặt Kibana ========= #
echo "[1/3] Cài đặt Kibana..."
# Cài đặt Java
apt install -y openjdk-11-jdk

# Cài đặt Elasticsearch
wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | apt-key add -
echo "deb https://artifacts.elastic.co/packages/7.x/apt stable main" | tee -a /etc/apt/sources.list.d/elastic-7.x.list
apt update

apt update && apt install -y kibana

# ========= Cấu hình Kibana ========= #
echo "[2/3] Cấu hình Kibana..."
sed -i "s|#server.host:.*|server.host: \"${KIBANA_HOST}\"|" /etc/kibana/kibana.yml
sed -i "s|#elasticsearch.hosts:.*|elasticsearch.hosts: [\"http://${ELASTIC_IP}:9200\"]|" /etc/kibana/kibana.yml

# ========= Khởi động dịch vụ ========= #
echo "[3/3] Khởi động Kibana..."
systemctl daemon-reexec
systemctl enable --now kibana
systemctl status kibana

echo "✅ Hoàn tất cài đặt Kibana!"
