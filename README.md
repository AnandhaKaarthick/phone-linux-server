# 📱 Phone Linux Server — Samsung Galaxy J7 Prime

[![Platform](https://img.shields.io/badge/Platform-Android_8.1-3DDC84?style=flat&logo=android&logoColor=white)](docs/02-android-setup.md)
[![Server OS](https://img.shields.io/badge/Server-Ubuntu_LTS-E95420?style=flat&logo=ubuntu&logoColor=white)](docs/06-server-setup.md)
[![Security Lab](https://img.shields.io/badge/Security-Kali_NetHunter-557C94?style=flat&logo=kalilinux&logoColor=white)](docs/04-kali-nethunter.md)
[![Web Server](https://img.shields.io/badge/Proxy-Nginx_+_Gunicorn-009639?style=flat&logo=nginx&logoColor=white)](docs/06-server-setup.md)
[![Backend](https://img.shields.io/badge/Backend-Python_Flask-000000?style=flat&logo=flask&logoColor=white)](projects/name-collector/app.py)
[![Remote Access](https://img.shields.io/badge/Tunnel-Tailscale_+_Cloudflare-F38020?style=flat&logo=cloudflare&logoColor=white)](docs/07-remote-access.md)
[![License](https://img.shields.io/badge/License-MIT-red.svg)](LICENSE)

> Transform an old, retired smartphone into a 24/7 self-hosted micro-server with a clean **dual-container architecture**: **Ubuntu LTS (`proot-distro`)** for your production **Nginx + Gunicorn + Flask** server, and **Kali NetHunter Rootless (`nh`)** isolated as an on-demand security lab — accessed over **Tailscale** and **Cloudflare Tunnels** with zero open router ports.

---

## 📑 Table of Contents
- [Why Use an Old Phone?](#-why-use-an-old-phone)
- [Hardware Specifications](#-hardware-specifications)
- [System Architecture](#-system-architecture)
- [Repository Structure](#-repository-structure)
- [Quick Start Guide](#-quick-start-guide)
- [Features & Capabilities](#-features--capabilities)
- [Complete Documentation Index](#-complete-documentation-index)
- [Key Engineering Breakthroughs](#-key-engineering-breakthroughs)
- [License](#-license)

---

## 💡 Why Use an Old Phone?

Old smartphones are virtually complete, high-performance single-board computers that outperform basic micro-controllers:

```
┌─────────────────────────┬─────────────────────────┬─────────────────────────┐
│ Smartphone Server       │ Raspberry Pi 4          │ Old Laptop / Desktop    │
├─────────────────────────┼─────────────────────────┼─────────────────────────┤
│ 💰 Cost: $0 (repurposed)│ 💰 Cost: $45 - $120+    │ 💰 Cost: $0 - $200      │
│ 🔋 Built-in UPS Battery │ ❌ Dies on power cut    │ ⚠️ Bulky degraded pack  │
│ ⚡ Power: 2W - 4W        │ ⚡ Power: 5W - 15W       │ ⚡ Power: 45W - 120W    │
│ 📶 Wi-Fi + 4G LTE Backup│ 📶 Wi-Fi / Ethernet only│ 📶 Wi-Fi / Ethernet     │
│ 📱 Integrated Display   │ ❌ Headless / HDMI      │ 🖥️ Large screen         │
│ 🤫 Fanless & Silent     │ ⚠️ Needs heatsink/fan   │ ⚠️ Loud fans            │
└─────────────────────────┴─────────────────────────┴─────────────────────────┘
```

---

## ⚙️ Hardware Specifications

The primary server node in this project was built on a **Samsung Galaxy J7 Prime / Prime2**:

- **Model**: SM-G611F / SM-G610F
- **SoC**: Samsung Exynos 7870 Octa
- **CPU**: 8-Core ARM Cortex-A53 @ 1.6 GHz (ARMv8 64-bit architecture)
- **RAM**: 3 GB LPDDR3
- **Internal Storage**: 32 GB eMMC 5.1 (with MicroSD slot for expansion)
- **Battery**: 3,300 mAh (serves as an emergency uninterruptible power supply)
- **Operating System**: Android 8.1 Oreo (Samsung Experience UI), **100% Rootless**

---

## 🏗️ System Architecture

```
                                  PUBLIC INTERNET
                   (Browsers, Laptop SSH, Mobile Apps Anywhere)
                                         │
                   ┌─────────────────────┴─────────────────────┐
                   │                                           │
         Tailscale VPN (Private SSH)                 Cloudflare Tunnel (HTTPS)
                   │                                           │
                   ▼                                           ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                      SAMSUNG GALAXY J7 PRIME (SM-G611F)                     │
│                             Android 8.1 Host OS                             │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐  │
│  │                       TERMUX (Doorway & Supervisor)                   │  │
│  │  - CPU Wake Lock (`termux-wake-lock`)                                 │  │
│  │  - OpenSSH Server on Port 8022 (`sshd`)                               │  │
│  │  - Termux:Boot auto-start (`~/.termux/boot/start.sh`)                 │  │
│  │                                                                       │  │
│  │  ┌─────────────────────────────────┐  ┌────────────────────────────┐  │  │
│  │  │  UBUNTU LTS (`proot-distro`)    │  │  KALI NETHUNTER (`nh`)     │  │  │
│  │  │  [Dedicated Production Server]  │  │  [Isolated Security Lab]   │  │  │
│  │  │                                 │  │                            │  │  │
│  │  │  • Nginx Reverse Proxy (:8080)  │  │  • Nmap (-sT), Hydra       │  │  │
│  │  │  • Gunicorn WSGI (:5000)        │  │  • Sqlmap, Tcpdump, Nc     │  │  │
│  │  │  • Flask / Python Apps          │  │  • Whois, Dig, Tmux        │  │  │
│  │  │  • Cloudflared Tunnel           │  │  (0 MB RAM when idle)      │  │  │
│  │  └─────────────────────────────────┘  └────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 📁 Repository Structure

```
phone-linux-server/
│
├── README.md                      # Complete project manual and quickstart
├── LICENSE                        # MIT License
├── .gitignore                     # Git ignore rules for logs, databases, and keys
├── .env.example                   # Template for tokens, email alerts, and credentials
│
├── docs/                          # Comprehensive technical documentation series
│   ├── 01-planning.md             # Hardware selection, J7 Prime specs, engineering roadmap
│   ├── 02-android-setup.md        # Factory reset, FRP recovery, developer options, battery tweaks
│   ├── 03-termux-setup.md         # F-Droid Termux, storage permissions, wake-lock, base utilities
│   ├── 04-kali-nethunter.md       # Kali NetHunter Rootless, proot, GPG keyring fix, security tools
│   ├── 05-ssh-setup.md            # OpenSSH, Windows ~/.ssh/config, WinSCP SFTP file manager
│   ├── 06-server-setup.md         # Nginx (port 8080), Gunicorn WSGI, Flask API, SQLite integration
│   ├── 07-remote-access.md        # Cloudflare Tunnel, Ngrok, Tailscale mesh, Bore, Pinggy
│   ├── 08-app-development.md      # Expo Go, Vite network hosting, Android ADB debugging
│   └── 09-troubleshooting.md      # 15+ real-world errors encountered and verified solutions
│
├── scripts/                       # Modular shell automation scripts
│   ├── boot/
│   │   ├── start.sh               # Termux:Boot script (wake lock + services + email alert)
│   │   └── termux-boot-setup.sh   # Installs start.sh into ~/.termux/boot/
│   ├── server/
│   │   ├── start-server.sh        # Start Nginx + Gunicorn + Cloudflare tunnel
│   │   ├── stop-server.sh         # Cleanly terminate all running server processes
│   │   └── status.sh              # Live health monitor for processes, ports, and memory
│   └── setup/
│       ├── 01-termux-init.sh      # Baseline packages, storage, and sshd initialization
│       ├── 02-install-nethunter.sh# Kali NetHunter rootless installer + GPG fix
│       ├── 03-install-tools.sh    # Security tools (Nmap, hydra, sqlmap, curl, etc.)
│       └── 04-install-server.sh   # Production web stack (Nginx, Gunicorn, Flask)
│
├── configs/                       # Configuration templates
│   ├── nginx/
│   │   └── default.conf           # Reverse proxy configuration (Port 8080 -> 5000)
│   ├── ssh/
│   │   ├── config.example         # Client-side ~/.ssh/config alias setup
│   │   └── sshd_config.example    # Termux OpenSSH server configuration (Port 8022)
│   ├── cloudflared/
│   │   └── config.yml.example     # Cloudflare ingress rules and named tunnel config
│   └── msmtp/
│       └── msmtprc.example        # msmtp Gmail SMTP config template
│
└── projects/                      # Applications running on the server
    ├── hello-world/
    │   ├── app.py                 # Lightweight health check and JSON API
    │   └── requirements.txt
    └── name-collector/
        ├── app.py                 # Full interactive guestbook with SQLite and dark-mode UI
        ├── requirements.txt
        └── README.md
```

---

## 🚀 Quick Start Guide

### Step 1: Prepare Android Host
1. Factory reset phone to clean background bloatware.
2. Enable **Developer Options** and toggle **USB Debugging** to ON.
3. In Android Battery Settings, exempt **Termux** from battery optimization.

### Step 2: Install Termux & Base Packages
1. Install **Termux** and **Termux:Boot** from [F-Droid](https://f-droid.org/packages/com.termux/) (do NOT use Play Store).
2. Launch Termux and run the automated initializer:
   ```bash
   curl -sSL https://raw.githubusercontent.com/anandhakaarthick/phone-linux-server/main/scripts/setup/01-termux-init.sh | sh
   ```
   *(Or clone this repository and run `bash scripts/setup/01-termux-init.sh`)*.
3. Note your phone's IP and Termux username (`whoami`).

### Step 3: Install Ubuntu Server & Kali Security Lab
```bash
# Install dedicated Ubuntu LTS production server (Nginx, Gunicorn, Flask, Cloudflared):
bash scripts/setup/04-install-server.sh

# (Optional) Install isolated Kali NetHunter security lab & tools:
bash scripts/setup/02-install-nethunter.sh
bash scripts/setup/03-install-tools.sh
```

### Step 4: Start the Server & Expose to Internet
Inside your Ubuntu container (`proot-distro login ubuntu`):
```bash
bash /root/bin/start-server.sh            # Start Nginx on :8080
bash /root/bin/start-server.sh --tunnel   # Also expose public HTTPS via Cloudflare
```
- Open on Tailscale / local network: `http://<PHONE-IP>:8080`
- Enter your isolated security lab anytime from Termux with: `nh`

---

## ✨ Features & Capabilities

- 🛡️ **Rootless Kali NetHunter**: Full Kali Rolling repositories running inside PRoot without voiding warranty or unlocking bootloader.
- ⚡ **Production Architecture**: Nginx reverse proxy buffering client requests and proxying to Gunicorn multi-worker WSGI.
- 💾 **Embedded Database Persistence**: SQLite3 database with full CRUD REST API endpoints.
- 🌍 **Global Remote Access**: Reach your server from college, home, or mobile data via Cloudflare Quick Tunnels or Tailscale VPN without router port forwarding.
- 🤖 **Zero-Touch Boot Automation**: Automatically acquires CPU wake lock, starts background services, extracts dynamic URLs, and emails the admin upon phone power-on.
- 📁 **Visual SFTP File Management**: Drag-and-drop code editing between laptop and phone server via WinSCP over port 8022.

---

## 📚 Complete Documentation Index

| Chapter | Topic | Highlights |
| :--- | :--- | :--- |
| [**01. Planning & Hardware**](docs/01-planning.md) | Specs & Roadmap | CSBS perspective, J7 Prime specs, 3-phone allocation strategy |
| [**02. Android Setup**](docs/02-android-setup.md) | Host OS Tuning | Factory reset, FRP recovery, Developer Options, scrcpy, battery life |
| [**03. Termux Environment**](docs/03-termux-setup.md) | Base Setup | F-Droid vs Play Store, storage permissions, wake lock, OpenSSH on 8022 |
| [**04. Kali NetHunter**](docs/04-kali-nethunter.md) | Linux Layer | PRoot container, official GPG keyring fix, Nmap -sT, security tools |
| [**05. SSH Configuration**](docs/05-ssh-setup.md) | Remote Control | Windows PowerShell config, Host aliases, WinSCP SFTP integration |
| [**06. Web Server Stack**](docs/06-server-setup.md) | Production Server | Nginx port 8080 fix, Gunicorn WSGI, Flask API, process management |
| [**07. Remote Access**](docs/07-remote-access.md) | Global Tunneling | Comparison of Cloudflare, Tailscale, Ngrok, Bore, Pinggy |
| [**08. App Development**](docs/08-app-development.md) | Mobile Testing | Vite host flag, Expo Go workflow, CapacitorJS, API integration |
| [**09. Troubleshooting**](docs/09-troubleshooting.md) | Field Solutions | 15+ real-world errors and verified working solutions |

---

## 🔬 Key Engineering Breakthroughs

1. **The Kali GPG Keyring Resolution**: When Kali refreshed repository signing keys, minimal rootfs containers failed to authenticate packages. We wrote an in-place Python script that extracted and dearmored `https://archive.kali.org/archive-key.asc` without external dependencies.
2. **The Port 80 Privilege Barrier**: Solved Linux kernel unprivileged port restrictions by placing Nginx on port 8080 and using Cloudflare edge routing to seamlessly expose standard HTTPS (port 443) to the public.
3. **Overcoming Android Deep Sleep**: Combined `termux-wake-lock` with Android OS battery optimization exclusions to maintain uninterrupted TCP connections and server responsiveness 24/7.
4. **Tailscale Android Host Bridge**: Bypassed PRoot `/dev/net/tun` kernel driver restrictions by executing Tailscale at the Android host layer while binding server ports to all interfaces (`0.0.0.0`).

---

## 📄 License
This project is open-source software licensed under the [MIT License](LICENSE).
