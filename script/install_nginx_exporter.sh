#!/bin/bash

# ========= Thông số tùy chỉnh ========= #
EXPORTER_VERSION="0.11.0"
EXPORTER_BIN="/usr/local/bin/nginx-prometheus-exporter"
METRICS_PORT=8080
SCRAPE_URI="http://localhost:${METRICS_PORT}/stub_status"
NGINX_CONF="/etc/nginx/conf.d/status.conf"
SERVICE_FILE="/etc/systemd/system/nginx_exporter.service"

echo "[1/6] Tải Nginx Prometheus Exporter v$EXPORTER_VERSION..."
# Cài đặt nginx
apt install nginx

cd /tmp
wget -q https://github.com/nginxinc/nginx-prometheus-exporter/releases/download/v${EXPORTER_VERSION}/nginx-prometheus-exporter_${EXPORTER_VERSION}_linux_amd64.tar.gz
tar -xzf nginx-prometheus-exporter_${EXPORTER_VERSION}_linux_amd64.tar.gz
mv nginx-prometheus-exporter /usr/local/bin/

echo "[2/6] Tạo user 'nginx' nếu chưa có..."
id nginx &>/dev/null || useradd --no-create-home --shell /bin/false nginx

echo "[3/6] Cấu hình Nginx để expose metrics tại ${SCRAPE_URI}..."
cat <<EOF > ${NGINX_CONF}
server {
    listen ${METRICS_PORT};
    server_name localhost;

    location /stub_status {
        stub_status;
        allow 127.0.0.1;
        deny all;
    }
}
EOF

echo "→ Kiểm tra và reload Nginx..."
nginx -t && systemctl reload nginx

echo "[4/6] Tạo systemd service tại ${SERVICE_FILE}..."
cat <<EOF > ${SERVICE_FILE}
[Unit]
Description=NGINX Prometheus Exporter
After=nginx.service

[Service]
Type=simple
User=nginx
Group=nginx
ExecStart=${EXPORTER_BIN} \\
    -nginx.scrape-uri=${SCRAPE_URI}

[Install]
WantedBy=multi-user.target
EOF

echo "[5/6] Reload systemd daemon..."
systemctl daemon-reexec
systemctl daemon-reload

echo "[6/6] Khởi động và kích hoạt nginx_exporter..."
systemctl start nginx_exporter
systemctl enable nginx_exporter

echo "✅ Hoàn tất cài đặt Nginx Exporter!"
echo "🟢 Metrics sẽ hiển thị tại: ${SCRAPE_URI}"
