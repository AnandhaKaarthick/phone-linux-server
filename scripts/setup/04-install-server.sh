#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Step 4: Install Dedicated Ubuntu Server Container (Nginx + Gunicorn + Flask)
# ==============================================================================

set -e

echo "[+] Setting up Ubuntu Server via proot-distro..."

if ! command -v proot-distro >/dev/null 2>&1; then
    pkg install -y proot-distro
fi

if ! proot-distro list 2>&1 | grep -q "ubuntu.*installed"; then
    proot-distro install ubuntu
fi

echo "[+] Installing Nginx + Gunicorn + Flask + Cloudflared inside Ubuntu..."

proot-distro login ubuntu -- /bin/bash -c '
    set -e
    export DEBIAN_FRONTEND=noninteractive
    echo "nameserver 8.8.8.8" > /etc/resolv.conf
    echo "nameserver 8.8.4.4" >> /etc/resolv.conf

    apt-get update -y
    apt-get install -y nginx gunicorn python3-flask python3-flask-sqlalchemy curl wget git tmux ca-certificates procps net-tools

    # Install compatible cloudflared binary (2026.7.3 works on older 3.18 armhf kernels with --kernel 3.18.91)
    ARCH=$(dpkg --print-architecture)
    CF_BIN="cloudflared-linux-arm"
    [ "$ARCH" = "arm64" ] && CF_BIN="cloudflared-linux-arm64"
    wget -qO /usr/local/bin/cloudflared "https://github.com/cloudflare/cloudflared/releases/download/2026.7.3/${CF_BIN}"
    chmod +x /usr/local/bin/cloudflared

    # Ensure clean workspace directories
    mkdir -p /root/projects/static /root/bin /root/logs /var/www/j7prime

    cat << "HTML" > /var/www/j7prime/server-ready.html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>J7 Prime Ubuntu Server</title>
<style>
  body{font-family:system-ui,sans-serif;background:#0f172a;color:#e2e8f0;display:flex;align-items:center;justify-content:center;min-height:100vh;margin:0;padding:1rem}
  .card{max-width:460px;background:#1e293b;border:1px solid #334155;border-radius:12px;padding:1.75rem}
  .badge{display:inline-block;font-size:.75rem;font-weight:700;color:#10b981;background:rgba(16,185,129,.15);padding:.25rem .7rem;border-radius:999px;margin-bottom:.75rem}
  h1{margin:0 0 .5rem;font-size:1.35rem;color:#fff}
  p,li{color:#94a3b8;font-size:.9rem;line-height:1.5}
  code{background:#0f172a;padding:.15rem .4rem;border-radius:4px;color:#38bdf8}
</style>
</head>
<body>
  <div class="card">
    <div class="badge">UBUNTU SERVER ONLINE</div>
    <h1>Samsung Galaxy J7 Prime</h1>
    <p>Nginx is running on port <code>8080</code> and ready to reverse-proxy your apps on port <code>5000</code>.</p>
    <ul>
      <li>Place projects in <code>/root/projects/</code></li>
      <li>Start any WSGI app on <code>127.0.0.1:5000</code></li>
      <li>Security tools remain isolated in Kali (<code>nh</code>)</li>
    </ul>
  </div>
</body>
</html>
HTML

    cat << "NGX" > /etc/nginx/sites-available/default
server {
    listen 8080 default_server;
    listen [::]:8080 default_server;
    server_name localhost _;

    access_log /root/logs/nginx-access.log;
    error_log /root/logs/nginx-error.log;
    client_max_body_size 25M;

    error_page 502 =200 /server-ready.html;
    location = /server-ready.html {
        root /var/www/j7prime;
        internal;
    }

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    location /static {
        alias /root/projects/static;
    }
}
NGX

    nginx -t
    echo "[+] Ubuntu web server stack configured successfully."
'
