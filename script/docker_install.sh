#!/bin/bash

# Script cài đặt Docker và Docker Compose trên Ubuntu/Debian
# Phiên bản cập nhật phù hợp với các hệ thống mới (không dùng apt-key)

# Kiểm tra quyền root
if [ "$(id -u)" -ne 0 ]; then
  echo "Vui lòng chạy script này với quyền root hoặc sudo." >&2
  exit 1
fi

# Cài đặt các gói phụ thuộc
apt-get update
apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    software-properties-common \
    gnupg

# Thêm GPG key và repository Docker (cách mới)
mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

# Cài đặt Docker Engine
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io

# Khởi động và kích hoạt Docker
systemctl enable docker
systemctl start docker

# Cài đặt Docker Compose
COMPOSE_VERSION="v2.23.0"
curl -L "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" \
  -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Kiểm tra phiên bản Docker và Docker Compose
echo "Cài đặt hoàn tất!"
echo "Docker version:"
docker --version
echo "Docker Compose version:"
docker-compose --version
