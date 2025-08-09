#!/bin/bash
# Cài đặt Zabbix Agent 7.0.1 cho Ubuntu 24.04

ZBX_SERVER="192.168.73.154"
ZBX_HOSTNAME="web"

echo "[1/4] Cài đặt repository Zabbix 7.0.1..."
wget https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_7.0-1+ubuntu24.04_all.deb
dpkg -i zabbix-release_7.0-1+ubuntu24.04_all.deb
apt update

echo "[2/4] Cài đặt Zabbix Agent..."
apt install -y zabbix-agent

echo "[3/4] Cấu hình Zabbix Agent..."
sed -i "s/^Server=.*/Server=${ZBX_SERVER}/" /etc/zabbix/zabbix_agentd.conf
sed -i "s/^ServerActive=.*/ServerActive=${ZBX_SERVER}/" /etc/zabbix/zabbix_agentd.conf
sed -i "s/^Hostname=.*/Hostname=${ZBX_HOSTNAME}/" /etc/zabbix/zabbix_agentd.conf

echo "[4/4] Khởi động và bật dịch vụ Zabbix Agent..."
systemctl restart zabbix-agent
systemctl enable zabbix-agent

echo "✅ Hoàn tất. Vui lòng thêm host '${ZBX_HOSTNAME}' vào Zabbix Server UI."
