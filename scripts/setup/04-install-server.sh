#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Step 4: Install Production Web Server Stack (Nginx + Gunicorn + Flask)
# ==============================================================================

set -e

echo "[+] Setting up Nginx + Gunicorn + Flask stack inside Kali..."

proot-distro login kali -- /bin/bash -c "
    set -e
    apt update -y
    apt install -y nginx gunicorn python3-flask python3-flask-sqlalchemy

    # Ensure projects and log folders exist
    mkdir -p /home/kali/projects/static
    mkdir -p /home/kali/logs

    # Configure Nginx reverse proxy on port 8080 (port 80 requires unprivileged cap)
    cat << 'EOF' > /etc/nginx/sites-available/default
server {
    listen 8080 default_server;
    listen [::]:8080 default_server;
    server_name localhost _;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    }

    location /static {
        alias /home/kali/projects/static;
    }
}
EOF

    # Test nginx syntax
    nginx -t
    echo '[+] Nginx configuration verified.'
"

echo "[+] Web server stack installed and configured successfully."
