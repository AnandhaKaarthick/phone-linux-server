"""
Hello World & Health Check Microservice
Designed for lightweight execution on Samsung Galaxy J7 Prime (ARMv8 / Android 8.1).
Can be run standalone or managed via Gunicorn WSGI behind Nginx.
"""

from flask import Flask, jsonify
import platform
import time

app = Flask(__name__)
START_TIME = time.time()

@app.route('/')
def home():
    """Root health and server diagnostic endpoint."""
    return jsonify({
        "status": "online",
        "server": "Samsung Galaxy J7 Prime Server",
        "environment": "Kali NetHunter Rootless (PRoot ARM64)",
        "uptime_seconds": round(time.time() - START_TIME, 2),
        "platform": platform.platform(),
        "machine": platform.machine(),
        "message": "Hello from Phone Linux Server!"
    })

@app.route('/hello')
def hello():
    """Simple greeting endpoint for API verification."""
    return jsonify({
        "message": "Hello World!",
        "device": "Samsung Galaxy J7 Prime (SM-G611F)",
        "os": "Kali Linux Rolling"
    })

if __name__ == '__main__':
    # Default development port 5000 (proxied by Nginx on port 8080)
    app.run(host='0.0.0.0', port=5000, debug=False)
