#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Phone Linux Server - Automated Boot Sequence
# Triggered automatically upon device power-on via Termux:Boot.
# ==============================================================================

echo "[+] Initiating Phone Linux Server boot sequence at $(date)..."

# 1. Acquire Android CPU Wake Lock to prevent deep sleep and CPU throttling
termux-wake-lock
echo "[+] CPU wake lock active."

# 2. Start OpenSSH Server in Termux (Port 8022)
if ! pgrep -x "sshd" > /dev/null; then
    sshd
    echo "[+] OpenSSH server started on port 8022."
else
    echo "[*] OpenSSH server already active."
fi

# 3. Wait 5 seconds for Wi-Fi / Hotspot / Network interfaces to stabilize
sleep 5

# 4. Launch Kali NetHunter Linux Container & Internal Services
# - Fixes DNS resolvers (/etc/resolv.conf)
# - Starts Nginx reverse proxy (Port 8080)
# - Starts Gunicorn WSGI server for Flask application (Port 5000)
# - Starts Cloudflare Quick Tunnel and logs URLs
proot-distro login kali -- /bin/bash -c "
    echo 'nameserver 8.8.8.8' > /etc/resolv.conf
    echo 'nameserver 8.8.4.4' >> /etc/resolv.conf

    # Start Nginx
    nginx 2>/dev/null

    # Kill any stale Gunicorn process and start fresh
    pkill -f 'gunicorn' 2>/dev/null
    cd /home/kali/projects/name-collector || cd /home/kali/projects
    gunicorn --bind 0.0.0.0:5000 --workers 2 --daemon app:app

    # Start Cloudflare HTTP tunnel for public access
    cloudflared tunnel --url http://localhost:5000 >> /home/kali/cloudflared.log 2>&1 &
" &

echo "[+] Linux layer and web services spawned."

# 5. Allow tunnels 15 seconds to connect to edge nodes and write logs
sleep 15

# 6. Extract dynamic public URLs & local network IP
WEB_URL=$(proot-distro login kali -- grep -o 'https://.*trycloudflare.com' /home/kali/cloudflared.log | tail -n 1)
LOCAL_IP=$(ip route 2>/dev/null | grep src | awk '{print $NF}' | head -n 1)
[ -z "$LOCAL_IP" ] && LOCAL_IP="Detecting..."

echo "========================================================"
echo " Server Online Status"
echo " Local SSH: ssh $(whoami)@${LOCAL_IP} -p 8022"
echo " Local Web: http://${LOCAL_IP}:8080"
echo " Public Web: ${WEB_URL:-Starting or Not Configured}"
echo "========================================================"

# 7. Optional Email Dispatch via msmtp (if ~/.msmtprc exists)
if [ -f "$HOME/.msmtprc" ]; then
    RECIPIENT=$(grep -E '^from\s+' "$HOME/.msmtprc" | awk '{print $2}')
    if [ -n "$RECIPIENT" ]; then
        echo -e "Subject: 🚀 J7 Prime Server Online Alert\n\nYour Samsung Galaxy J7 Prime Server has booted!\n\nLOCAL NETWORK ACCESS:\n  SSH: ssh $(whoami)@${LOCAL_IP} -p 8022\n  Web: http://${LOCAL_IP}:8080\n\nPUBLIC CLOUDFLARE ACCESS:\n  Web App: ${WEB_URL:-Check cloudflared.log}\n\nBoot Timestamp: $(date)\nDevice: Samsung Galaxy J7 Prime (SM-G611F)" | msmtp "$RECIPIENT"
        echo "[+] Email notification dispatched to $RECIPIENT."
    fi
fi

# 8. Optional Push Notification via ntfy.sh
# curl -s -d "J7 Prime Server Online! Public URL: $WEB_URL" ntfy.sh/your-topic-here > /dev/null 2>&1
