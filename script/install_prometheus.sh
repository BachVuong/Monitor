#!/bin/bash

echo "[1/8] Tải và giải nén Prometheus..."
cd /opt
wget https://github.com/prometheus/prometheus/releases/download/v2.47.0/prometheus-2.47.0.linux-amd64.tar.gz
tar xvfz prometheus-2.47.0.linux-amd64.tar.gz
mv prometheus-2.47.0.linux-amd64 /etc/prometheus

echo "[2/8] Tạo user và thư mục Prometheus..."
useradd --no-create-home --shell /bin/false prometheus
mkdir -p /var/lib/prometheus
chown prometheus:prometheus /var/lib/prometheus
chown -R prometheus:prometheus /etc/prometheus

echo "[3/8] Tạo systemd service cho Prometheus..."
cat <<EOF > /etc/systemd/system/prometheus.service
[Unit]
Description=Prometheus
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/etc/prometheus/prometheus \\
    --config.file /etc/prometheus/prometheus.yml \\
    --storage.tsdb.path /var/lib/prometheus/ \\
    --web.console.templates=/etc/prometheus/consoles \\
    --web.console.libraries=/etc/prometheus/console_libraries

[Install]
WantedBy=multi-user.target
EOF

echo "[4/8] Cấu hình Prometheus (prometheus.yml)..."
cat <<EOF > /etc/prometheus/prometheus.yml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

alerting:
  alertmanagers:
    - static_configs:
        - targets:
          - localhost:9093

rule_files:
  - alert.rules.yml

scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: 'node'
    static_configs:
      - targets: ['192.168.73.162:9100']

  - job_name: 'nginx'
    static_configs:
      - targets: ['192.168.73.162:9113']
EOF

echo "[5/8] Tạo file rule mẫu (alert.rules.yml)..."
cat <<EOF > /etc/prometheus/alert.rules.yml
# Đây là file rule mẫu, bạn có thể chỉnh sửa theo nhu cầu
groups:
- name: example
  rules:
  - alert: InstanceDown
    expr: up == 0
    for: 1m
    labels:
      severity: critical
    annotations:
      summary: "Instance {{ \$labels.instance }} down"
      description: "{{ \$labels.instance }} không phản hồi trong 1 phút."
EOF

echo "[6/8] Phân quyền lại toàn bộ thư mục Prometheus..."
chown -R prometheus:prometheus /etc/prometheus

echo "[7/8] Khởi động dịch vụ Prometheus..."
systemctl daemon-reload
systemctl start prometheus
systemctl enable prometheus

echo "[8/8] Kiểm tra trạng thái dịch vụ..."
systemctl status prometheus --no-pager
