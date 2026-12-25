#!/bin/bash
# ==============================================================================
# Start Web Server Stack (Run inside Ubuntu container via tmux + proot-distro)
# ==============================================================================

set -e

LOG_DIR="/root/logs"
PROJECT_DIR="${PROJECT_DIR:-}"
mkdir -p "$LOG_DIR" /root/projects/static

echo "[+] Starting Phone Ubuntu Web Server stack..."

# 1. Update DNS resolvers
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "nameserver 8.8.4.4" >> /etc/resolv.conf

# 2. Optional Gunicorn WSGI if PROJECT_DIR is provided and contains app.py
if [ -n "$PROJECT_DIR" ] && [ -f "$PROJECT_DIR/app.py" ]; then
    pkill -f "gunicorn.*app:app" 2>/dev/null || true
    cd "$PROJECT_DIR"
    gunicorn --bind 0.0.0.0:5000 \
             --workers 2 \
             --access-logfile "$LOG_DIR/gunicorn-access.log" \
             --error-logfile "$LOG_DIR/gunicorn-error.log" \
             --daemon \
             app:app
    echo "[+] Gunicorn WSGI running on 127.0.0.1:5000 (2 workers)."
fi

# 3. Optional Cloudflare quick tunnel for instant public HTTPS URL
if [ "${1:-}" = "--tunnel" ] && command -v cloudflared >/dev/null 2>&1; then
    pkill -f "cloudflared tunnel" 2>/dev/null || true
    cloudflared tunnel --url http://localhost:8080 > "$LOG_DIR/cloudflared.log" 2>&1 &
    echo "[+] Cloudflare tunnel launching..."
fi

# 4. Run Nginx in foreground so proot --kill-on-exit stays alive
echo "[+] Starting Nginx in foreground on port 8080..."
exec nginx -g "daemon off;"
