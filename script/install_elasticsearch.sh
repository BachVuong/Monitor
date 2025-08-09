#!/bin/bash

echo "[1/6] Cài đặt Java (OpenJDK 11)..."
apt update
apt install -y openjdk-11-jdk

echo "[2/6] Thêm GPG key và repository cho Elasticsearch..."
wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | apt-key add -
echo "deb https://artifacts.elastic.co/packages/7.x/apt stable main" | tee /etc/apt/sources.list.d/elastic-7.x.list

echo "[3/6] Cài đặt Elasticsearch..."
apt update
apt install -y elasticsearch

echo "[4/6] Cấu hình Elasticsearch (network.host và http.port)..."
sed -i 's/#network.host: 192.168.0.1/network.host: 192.168.73.160/' /etc/elasticsearch/elasticsearch.yml
sed -i 's/#http.port: 9200/http.port: 9200/' /etc/elasticsearch/elasticsearch.yml

echo "[5/6] Khởi động và kích hoạt Elasticsearch..."
systemctl start elasticsearch
systemctl enable elasticsearch

echo "[6/6] Kiểm tra trạng thái dịch vụ Elasticsearch:"
systemctl status elasticsearch --no-pager
