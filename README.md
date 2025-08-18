Hệ thống giám sát tập trung tích hợp **Zabbix, Prometheus, ELK Stack, Grafana** với cảnh báo realtime qua **Discord**.

## 🎯 Mục tiêu

* Giám sát toàn diện: CPU, RAM, Disk, Network, dịch vụ web.
* Phân tích log tập trung: ELK Stack thu thập & trực quan hóa log.
* Cảnh báo realtime: Thông báo qua Discord khi có sự cố/bảo mật.
* Trực quan hóa dữ liệu: Dashboard hợp nhất trên Grafana.

## 🏗 Kiến trúc hệ thống

* **Zabbix** → Giám sát tài nguyên hệ thống.
* **Prometheus** → Thu thập metrics, alert service.
* **Alertmanager** → Quản lý cảnh báo Prometheus.
* **ELK Stack (Elasticsearch + Logstash + Kibana)** → Quản trị log tập trung.
* **Grafana** → Dashboard hợp nhất từ nhiều nguồn dữ liệu.
* **Discord Webhook** → Kênh cảnh báo tức thời.

## 📂 Thành phần triển khai

* **Monitor Server**: Zabbix, Prometheus, Grafana, Alertmanager.
* **Log Server**: Elasticsearch, Logstash, Kibana.
* **Web Server**: Nginx + Node Exporter + Filebeat.

## ⚙️ Công nghệ sử dụng

* Ubuntu 24.04 LTS
* Zabbix 7.0 LTS
* Prometheus v2.47 + Exporters
* Grafana OSS
* ELK Stack (7.x)
* Discord Webhook

## 🚀 Kết quả đạt được

* Dashboard hợp nhất: hiển thị hệ thống, log và cảnh báo realtime.
* Phát hiện & cảnh báo lỗi (CPU, RAM, Disk, HTTP 500, XSS, SQLi, brute force).
* Quản lý log tập trung, giảm thời gian điều tra sự cố.
* Hệ thống mở rộng dễ dàng khi thêm server mới.

## 👥 Đối tượng sử dụng

* Doanh nghiệp vận hành hệ thống web server.
* Nhóm IT/NOC/Sysadmin cần giám sát tập trung.


Bạn có muốn mình viết thêm phần **Installation Guide (Cài đặt nhanh)** trong README để sau này clone repo có thể triển khai ngay không?
