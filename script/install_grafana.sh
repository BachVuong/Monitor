#!/bin/bash

echo "[1/6] Cài đặt các gói phụ thuộc..."
apt-get update
apt-get install -y apt-transport-https software-properties-common wget gnupg2

echo "[2/6] Thêm GPG key cho Grafana..."
wget -q -O - https://packages.grafana.com/gpg.key | apt-key add -

echo "[3/6] Thêm repository Grafana vào sources.list..."
echo "deb https://packages.grafana.com/oss/deb stable main" | tee /etc/apt/sources.list.d/grafana.list

echo "[4/6] Cài đặt Grafana..."
apt-get update
apt-get install -y grafana

echo "[5/6] Khởi động và kích hoạt dịch vụ Grafana..."
systemctl start grafana-server
systemctl enable grafana-server

echo "[6/6] Mở cổng 3000 nếu cần thiết (UFW)..."
if command -v ufw >/dev/null 2>&1; then
    ufw allow 3000/tcp
    echo "✅ Đã mở cổng 3000/tcp qua UFW"
else
    echo "⚠️ UFW không được cài đặt, bỏ qua bước mở cổng"
fi

echo "🎯 Trạng thái Grafana:"
systemctl status grafana-server --no-pager
