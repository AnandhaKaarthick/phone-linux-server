#!/bin/bash
# ==============================================================================
# Start Web Server Stack (Run inside Kali NetHunter PRoot or via nh -c)
# ==============================================================================

set -e

PROJECT_DIR="$HOME/projects/name-collector"
LOG_DIR="$HOME/logs"
mkdir -p "$LOG_DIR"

echo "[+] Starting Phone Linux Web Server stack..."

# 1. Update DNS resolvers if network changed
echo "nameserver 8.8.8.8" | sudo tee /etc/resolv.conf > /dev/null
echo "nameserver 8.8.4.4" | sudo tee -a /etc/resolv.conf > /dev/null

# 2. Start or reload Nginx Reverse Proxy
if ! pgrep -x "nginx" > /dev/null; then
    sudo nginx
    echo "[+] Nginx started on port 8080."
else
    sudo nginx -s reload
    echo "[*] Nginx reloaded."
fi

# 3. Terminate existing Gunicorn instances
pkill -f "gunicorn.*app:app" || true

# 4. Start Gunicorn WSGI in background
if [ -d "$PROJECT_DIR" ]; then
    cd "$PROJECT_DIR"
    gunicorn --bind 0.0.0.0:5000 \
             --workers 2 \
             --access-logfile "$LOG_DIR/gunicorn-access.log" \
             --error-logfile "$LOG_DIR/gunicorn-error.log" \
             --daemon \
             app:app
    echo "[+] Gunicorn WSGI running on 127.0.0.1:5000 (2 workers)."
else
    echo "[-] Warning: $PROJECT_DIR not found. Skipping Gunicorn."
fi

# 5. Optional Cloudflare quick tunnel for instant public HTTPS URL
if command -v cloudflared &> /dev/null; then
    pkill -f "cloudflared tunnel" || true
    cloudflared tunnel --url http://localhost:5000 > "$LOG_DIR/cloudflared.log" 2>&1 &
    echo "[+] Cloudflare tunnel launching. Checking for public URL in 10 seconds..."
    sleep 10
    URL=$(grep -o 'https://.*trycloudflare.com' "$LOG_DIR/cloudflared.log" | tail -n 1)
    echo "=========================================================="
    echo " Live Public URL: ${URL:-Starting up, check logs/cloudflared.log}"
    echo "=========================================================="
fi

echo "[+] All services operational."
