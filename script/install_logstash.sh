#!/bin/bash

# ========= Thông số tuỳ chỉnh ========= #
LOGSTASH_PIPELINE_NAME="nginx"            # Tên pipeline
ELASTIC_IP="192.168.73.160"               # IP Elasticsearch
LISTEN_PORT=5044                          # Cổng nhận từ beats (filebeat...)

# ========= Cài đặt Logstash ========= #
echo "[1/3] Cài đặt Logstash..."
# Cài đặt Java
apt install -y openjdk-11-jdk

# Cài đặt Elasticsearch
wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | apt-key add -
echo "deb https://artifacts.elastic.co/packages/7.x/apt stable main" | tee -a /etc/apt/sources.list.d/elastic-7.x.list
apt update
apt update && apt install -y logstash

# ========= Tạo file pipeline cơ bản ========= #
echo "[2/3] Tạo pipeline: ${LOGSTASH_PIPELINE_NAME}.conf..."
cat <<EOF > /etc/logstash/conf.d/${LOGSTASH_PIPELINE_NAME}.conf
input {
  beats {
    port => ${LISTEN_PORT}
  }
}

filter {
  # <-- Bạn có thể thêm filter tùy chỉnh ở đây -->
}

output {
  elasticsearch {
    hosts => ["http://${ELASTIC_IP}:9200"]
    index => "%{[@metadata][beat]}-%{+YYYY.MM.dd}"
  }
}
EOF

# ========= Khởi động dịch vụ ========= #
echo "[3/3] Khởi động Logstash..."
systemctl daemon-reexec
systemctl enable --now logstash
systemctl status logstash

echo "✅ Hoàn tất cài đặt Logstash!"
