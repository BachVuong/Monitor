#!/usr/bin/python3
import requests
from datetime import datetime, timedelta
from elasticsearch import Elasticsearch
from zoneinfo import ZoneInfo

# Kết nối Elasticsearch
es = Elasticsearch(["http://192.168.73.160:9200"])

# Webhook Discord
DISCORD_WEBHOOK = "https://discord.com/api/webhooks/1401685018111250462/Pv9Why4X7SLk87lj45PC2g3zE5cu44S4ZEoOFFpWiXUef0sCKuKDzmmbGpB-xw_9Eaac"

INDEX_NAME = "filebeat-*"  # Dùng filebeat-* thay vì logs-*

def query_elasticsearch(index, query=None, aggs=None, size=0):
    """Hàm query Elasticsearch"""
    return es.search(index=index, query=query, aggs=aggs, size=size)

def count_application_errors():
    query = {
        "bool": {
            "should": [
                {"range": {"http_status": {"gte": 500}}},
                {"query_string": {"query": 'message:("Exception" OR "Error" OR "at [a-z]+\\.[a-z]+")'}}
            ],
            "minimum_should_match": 1,
            "filter": {"range": {"@timestamp": {"gte": "now-5m"}}}
        }
    }
    aggs = {"by_host": {"terms": {"field": "host.name.keyword"}}}
    res = query_elasticsearch(INDEX_NAME, query=query, aggs=aggs)
    return sum(b["doc_count"] for b in res.get("aggregations", {}).get("by_host", {}).get("buckets", []))

def count_security_alerts():
    query = {
        "bool": {
            "should": [
                {"match_phrase": {"message": "Failed password"}},
                {"query_string": {"query": 'message:("\' OR 1=1" OR "UNION SELECT" OR "<script>")'}},
                {"query_string": {"query": 'message:("/etc/passwd modified" OR "/etc/shadow accessed")'}}
            ],
            "minimum_should_match": 1,
            "filter": {"range": {"@timestamp": {"gte": "now-5m"}}}
        }
    }
    aggs = {"by_ip": {"terms": {"field": "source.ip.keyword"}}}
    res = query_elasticsearch(INDEX_NAME, query=query, aggs=aggs)
    return sum(b["doc_count"] for b in res.get("aggregations", {}).get("by_ip", {}).get("buckets", []))

def count_kernel_system_alerts():
    query = {
        "bool": {
            "should": [
                {"match_phrase": {"message": "segmentation fault"}},
                {"match_phrase": {"message": "core dumped"}}
            ],
            "minimum_should_match": 1,
            "filter": {"range": {"@timestamp": {"gte": "now-5m"}}}
        }
    }
    res = query_elasticsearch(INDEX_NAME, query=query)
    return res.get("hits", {}).get("total", {}).get("value", 0)

def count_performance_alerts():
    query = {
        "bool": {
            "must": [
                {"match_phrase": {"message": "duration_ms"}},
                {"range": {"duration_ms": {"gt": 1000}}}
            ],
            "filter": {"range": {"@timestamp": {"gte": "now-5m"}}}
        }
    }
    res = query_elasticsearch(INDEX_NAME, query=query)
    return res.get("hits", {}).get("total", {}).get("value", 0)

def count_hourly_summary():
    now = datetime.now(ZoneInfo("Asia/Ho_Chi_Minh"))
    start_time = (now - timedelta(hours=1)).isoformat()

    query = {
        "range": {"@timestamp": {"gte": start_time, "lte": now.isoformat()}}
    }

    # Thử cả 2 field log.level và log_level
    aggs = {
        "error_count": {"filter": {"bool": {"should": [
            {"term": {"log.level": "error"}},
            {"term": {"log_level": "error"}}
        ]}}},
        "problem_count": {"filter": {"bool": {"should": [
            {"term": {"log.level": "problem"}},
            {"term": {"log_level": "problem"}}
        ]}}},
        "critical_count": {"filter": {"bool": {"should": [
            {"term": {"log.level": "critical"}},
            {"term": {"log_level": "critical"}}
        ]}}}
    }

    res = query_elasticsearch(INDEX_NAME, query=query, aggs=aggs)
    aggs_res = res.get("aggregations", {})

    return {
        "error": aggs_res.get("error_count", {}).get("doc_count", 0),
        "problem": aggs_res.get("problem_count", {}).get("doc_count", 0),
        "critical": aggs_res.get("critical_count", {}).get("doc_count", 0)
    }

def send_discord_message(message):
    response = requests.post(DISCORD_WEBHOOK, json={"content": message})
    if response.status_code == 204:
        print("✅ Alert sent to Discord successfully.")
    else:
        print(f"❌ Failed to send alert: {response.status_code} - {response.text}")

if __name__ == "__main__":
    now_vn = datetime.now(ZoneInfo("Asia/Ho_Chi_Minh"))

    app_errors = count_application_errors()
    security_alerts = count_security_alerts()
    kernel_alerts = count_kernel_system_alerts()
    performance_alerts = count_performance_alerts()
    hourly_summary = count_hourly_summary()

    message = f"""📊 **ELK Alert Summary**
⏱ Thời gian: {now_vn.strftime('%Y-%m-%d %H:%M:%S')} Asia/Ho_Chi_Minh

🛠 **Application Errors:** {app_errors}
🔐 **Security Alerts:** {security_alerts}
🖥 **Kernel/System Alerts:** {kernel_alerts}
⚡ **Performance Alerts:** {performance_alerts}

📢 **1h Log Summary**
- Error: {hourly_summary['error']}
- Problem: {hourly_summary['problem']}
- Critical: {hourly_summary['critical']}
"""

    send_discord_message(message)