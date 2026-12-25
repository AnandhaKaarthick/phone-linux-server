#!/bin/bash
# ==============================================================================
# Gracefully stop all web services and tunnels inside Ubuntu container
# ==============================================================================

echo "[*] Stopping Phone Ubuntu Server services..."

if pgrep -f "gunicorn" >/dev/null 2>&1; then
    pkill -f "gunicorn"
    echo "[+] Gunicorn workers stopped."
else
    echo "[*] Gunicorn was not running."
fi

if pgrep -x "nginx" >/dev/null 2>&1; then
    nginx -s quit 2>/dev/null || pkill -x "nginx"
    echo "[+] Nginx stopped."
else
    echo "[*] Nginx was not running."
fi

if pgrep -f "cloudflared" >/dev/null 2>&1; then
    pkill -f "cloudflared"
    echo "[+] Cloudflared tunnel stopped."
fi

echo "[+] Server shutdown complete."
