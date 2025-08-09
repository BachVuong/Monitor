#!/bin/bash

# ========= Tuỳ chỉnh phiên bản ========= #
NODE_EXPORTER_VERSION="1.6.1"

# ========= Tải và cài Node Exporter ========= #
echo "[1/4] Tải Node Exporter version ${NODE_EXPORTER_VERSION}..."
cd /tmp
wget -q https://github.com/prometheus/node_exporter/releases/download/v${NODE_EXPORTER_VERSION}/node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz

echo "[2/4] Giải nén và cài đặt..."
tar -xzf node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz
cp node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64/node_exporter /usr/local/bin/
useradd --no-create-home --shell /bin/false node_exporter 2>/dev/null

# ========= Tạo service systemd ========= #
echo "[3/4] Tạo systemd service cho Node Exporter..."
cat <<EOF > /etc/systemd/system/node_exporter.service
[Unit]
Description=Prometheus Node Exporter
After=network-online.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=multi-user.target
EOF

# ========= Khởi động dịch vụ ========= #
echo "[4/4] Kích hoạt Node Exporter..."
systemctl daemon-reload
systemctl enable --now node_exporter

echo "✅ Cài đặt Node Exporter ${NODE_EXPORTER_VERSION} hoàn tất!"
