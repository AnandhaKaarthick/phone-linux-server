# 06 - Production Web Server Setup (Nginx + Gunicorn + Flask)

Building a reliable web server on mobile hardware requires separating concerns between a high-performance HTTP reverse proxy, a robust WSGI server, and the application layer.

---

## 1. Production Architecture Overview

```
HTTP Client (Browser / API)
             │
             ▼ Port 8080
┌───────────────────────────────────────┐
│         NGINX REVERSE PROXY           │
│  - Buffers slow client connections    │
│  - Serves static assets directly      │
│  - Protects upstream application      │
└──────────────────┬────────────────────┘
                   │
                   ▼ Port 5000 (Internal)
┌───────────────────────────────────────┐
│            GUNICORN WSGI              │
│  - Multi-worker process model (2x)    │
│  - Worker heartbeat monitoring        │
│  - Automatic worker restart on crash  │
└──────────────────┬────────────────────┘
                   │
                   ▼
┌───────────────────────────────────────┐
│        FLASK WEB APPLICATION          │
│  - REST API Routes (/api/names)       │
│  - Jinja / HTML interface             │
│  - SQLite database persistence        │
└───────────────────────────────────────┘
```

### Why NOT Use `flask run` Directly?
Flask's built-in development server is single-threaded, not optimized for concurrent connections, and easily halts on network pauses. Gunicorn pre-forks multiple worker processes to handle concurrent requests smoothly on the Exynos octa-core CPU.

---

## 2. Resolving the Port 80 Permission Issue
When starting Nginx with default settings in PRoot, you will encounter:
```
nginx: [emerg] bind() to 0.0.0.0:80 failed (13: Permission denied)
```
**Cause**: Linux restricts ports below 1024 to root capability. While PRoot emulates root file permissions, the underlying Android kernel prevents unprivileged apps from binding to privileged low ports.

**Fix**: Configure Nginx to listen on **port 8080**.

### Nginx Configuration File
Write this to `/etc/nginx/sites-available/default`:
```nginx
server {
    listen 8080 default_server;
    listen [::]:8080 default_server;
    server_name localhost _;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /static {
        alias /home/kali/projects/static;
    }
}
```

Verify syntax and start Nginx:
```bash
sudo nginx -t
sudo nginx
```

---

## 3. Running Gunicorn WSGI
From your project directory:
```bash
cd ~/projects/name-collector
gunicorn --bind 0.0.0.0:5000 --workers 2 --daemon app:app
```
- `--bind 0.0.0.0:5000`: Listens on local port 5000 for Nginx.
- `--workers 2`: Spawns two independent Python worker processes (optimal for 3GB RAM and low thermal load).
- `--daemon`: Detaches into the background.

---

## 4. Process Persistence via `tmux`
For interactive testing or live log streaming, `tmux` keeps sessions running even when your SSH connection closes:

```bash
# 1. Create a persistent session named 'server'
tmux new -s server

# 2. Run Gunicorn or your app
gunicorn --bind 0.0.0.0:5000 --workers 2 app:app

# 3. Detach safely by pressing: Ctrl+B followed by D
```

To reattach later:
```bash
tmux attach -t server
```

---

## 5. Verification
Test local access from another device on the same network:
- Open browser: `http://192.168.1.150:8080`
- API check: `curl -i http://192.168.1.150:8080/api/names`
