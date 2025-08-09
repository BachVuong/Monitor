import sys
import requests
import json

webhook_url = "https://Discord Webhook.com/api/webhooks/1234567890/AbCdEfGhIjK"

if len(sys.argv) < 4:
    print("Usage: Discord Webhook_alert.py <to> <subject> <message>")
    sys.exit(1)

to = sys.argv[1]       # Không dùng, nhưng Zabbix sẽ truyền vào
subject = sys.argv[2]
message = sys.argv[3]

data = {
    "content": f"🚨 **{subject}**\n{message}"
}

response = requests.post(webhook_url, data=json.dumps(data), headers={"Content-Type": "application/json"})

if response.status_code != 204:
    print(f"Failed to send alert: {response.status_code}, {response.text}")
