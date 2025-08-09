#!/bin/bash

echo "[1/7] Tải và giải nén Alertmanager..."
cd /opt
wget https://github.com/prometheus/alertmanager/releases/download/v0.27.0/alertmanager-0.27.0.linux-amd64.tar.gz
tar xvfz alertmanager-0.27.0.linux-amd64.tar.gz
mv alertmanager-0.27.0.linux-amd64 /etc/alertmanager

echo "[2/7] Tạo user và thư mục Alertmanager..."
groupadd -f alertmanager
useradd -g alertmanager --no-create-home --shell /bin/false alertmanager
mkdir -p /etc/alertmanager/templates /var/lib/alertmanager
chown -R alertmanager:alertmanager /etc/alertmanager
chown alertmanager:alertmanager /var/lib/alertmanager

echo "[3/7] Cài đặt binary Alertmanager..."
cp /etc/alertmanager/alertmanager /usr/local/bin/
cp /etc/alertmanager/amtool /usr/local/bin/
chown alertmanager:alertmanager /usr/local/bin/alertmanager
chown alertmanager:alertmanager /usr/local/bin/amtool
chmod 755 /usr/local/bin/alertmanager /usr/local/bin/amtool

echo "[4/7] Tạo file cấu hình Alertmanager (alertmanager.yml)..."
cat <<EOF > /etc/alertmanager/alertmanager.yml
global:
  resolve_timeout: 5m

route:
  receiver: discord
  group_wait: 10s
  group_interval: 30s
  repeat_interval: 1h

receivers:
  - name: discord
    webhook_configs:
      - url: "http://localhost:5001/webhook"
EOF
chown alertmanager:alertmanager /etc/alertmanager/alertmanager.yml
chmod 644 /etc/alertmanager/alertmanager.yml

echo "[5/7] Tạo systemd service cho Alertmanager..."
cat <<EOF > /etc/systemd/system/alertmanager.service
[Unit]
Description=Prometheus Alertmanager
After=network-online.target

[Service]
User=alertmanager
Group=alertmanager
Type=simple
ExecStart=/usr/local/bin/alertmanager \
  --config.file=/etc/alertmanager/alertmanager.yml \
  --storage.path=/var/lib/alertmanager

[Install]
WantedBy=multi-user.target
EOF
chmod 664 /etc/systemd/system/alertmanager.service

echo "[6/7] Khởi động dịch vụ Alertmanager..."
systemctl daemon-reload
systemctl start alertmanager
systemctl enable alertmanager

echo "[7/7] Kiểm tra trạng thái dịch vụ..."
systemctl status alertmanager --no-pager