#!/bin/bash
# ==============================================================================
# Gracefully stop all web services and tunnels
# ==============================================================================

echo "[*] Stopping Phone Linux Server services..."

# 1. Stop Gunicorn
if pgrep -f "gunicorn.*app:app" > /dev/null; then
    pkill -f "gunicorn.*app:app"
    echo "[+] Gunicorn workers stopped."
else
    echo "[*] Gunicorn was not running."
fi

# 2. Stop Nginx
if pgrep -x "nginx" > /dev/null; then
    sudo nginx -s quit 2>/dev/null || sudo pkill -x "nginx"
    echo "[+] Nginx stopped."
else
    echo "[*] Nginx was not running."
fi

# 3. Stop Tunnels
if pgrep -f "cloudflared" > /dev/null; then
    pkill -f "cloudflared"
    echo "[+] Cloudflared tunnel stopped."
fi

if pgrep -f "bore" > /dev/null; then
    pkill -f "bore"
    echo "[+] Bore tunnel stopped."
fi

if pgrep -f "ngrok" > /dev/null; then
    pkill -f "ngrok"
    echo "[+] Ngrok tunnel stopped."
fi

echo "[+] Server shutdown complete."
