from flask import Flask, request
import requests
import os

app = Flask(__name__)
DISCORD_WEBHOOK = os.getenv("DISCORD_WEBHOOK")

@app.route('/webhook', methods=['POST'])
def webhook():
    data = request.json
    if not data or 'alerts' not in data:
        return {"status": "no alerts"}, 400

    for alert in data['alerts']:
        title = alert['annotations'].get('summary', 'Alert')
        severity = alert['labels'].get('severity', 'info').upper()
        description = alert['annotations'].get('description', '')
        instance = alert['labels'].get('instance', 'unknown')
        time = alert.get('startsAt', 'N/A')

        message = (
            f"━━━━━━━━━━━━━━━━━━━\n"
            f"**{title}**\n"
            f"━━━━━━━━━━━━━━━━━━━\n"
            f"🏷 Severity: **{severity}**\n"
            f"📍 Instance: `{instance}`\n"
            f" Time: {time}\n"
            f"📝 Details:\n{description}\n"
            f"━━━━━━━━━━━━━━━━━━━"
        )

        requests.post(DISCORD_WEBHOOK, json={"content": message})

    return {"status": "ok"}

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5001)
