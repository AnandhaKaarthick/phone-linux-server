# 01 - Project Planning & Hardware Architecture

## 1. Project Background
As an engineering student (specializing in **Computer Science and Business Systems**), this project bridges hardware repurposing, systems programming, and production cloud architecture. Instead of letting old mobile devices gather dust, we transform an aging smartphone into a dedicated 24/7 self-hosted Linux micro-server.

### Why a Smartphone Over a Raspberry Pi?
| Feature | Smartphone Server (J7 Prime) | Raspberry Pi 4 | Old Laptop / PC |
| :--- | :--- | :--- | :--- |
| **Initial Cost** | **\$0** (repurposed e-waste) | \$45 – \$120 (plus accessories) | \$0 – \$200 |
| **Built-in UPS Battery** | **Yes** (integrated 3300 mAh battery) | No (dies immediately on power cut) | Yes, but bulky battery |
| **Power Consumption** | **2W – 4W** under load | 5W – 15W | 45W – 120W |
| **Integrated Display** | **Yes** (touchscreen for emergency status) | No (headless or HDMI) | Yes |
| **Connectivity** | **Wi-Fi + 4G LTE Cellular Backup** | Wi-Fi / Ethernet only | Wi-Fi / Ethernet |
| **Form Factor** | Pocket-sized, silent, fanless | Small board | Large and noisy |

---

## 2. Multi-Device Strategy (3-Phone Plan)
In our planning phase, we evaluated three decommissioned phones and assigned specialized roles:

```
┌────────────────────────────────────────────────────────────────────────┐
│                        3-PHONE ALLOCATION PLAN                         │
├─────────────────────────┬──────────────────────┬───────────────────────┤
│ Device                  │ Condition            │ Assigned Role         │
├─────────────────────────┼──────────────────────┼───────────────────────┤
│ 1. Galaxy J7 Prime2     │ Good display/battery │ Main 24/7 Server Node │
│    (SM-G611F)           │                      │ Kali NetHunter, Nginx │
├─────────────────────────┼──────────────────────┼───────────────────────┤
│ 2. Galaxy J7 Prime      │ Good display         │ App Development Node  │
│    (Secondary)          │                      │ Expo Go, React Native │
├─────────────────────────┼──────────────────────┼───────────────────────┤
│ 3. Broken Screen Phone  │ Working board        │ Headless Worker Node  │
│                         │                      │ scrcpy / ADB managed  │
└─────────────────────────┴──────────────────────┴───────────────────────┘
```

---

## 3. Hardware Specifications (Samsung Galaxy J7 Prime / J7 Prime2)
- **Model Number**: SM-G611F / SM-G610F
- **SoC**: Samsung Exynos 7870 Octa
- **CPU**: 8x 1.6 GHz ARM Cortex-A53 (64-bit ARMv8 architecture)
- **GPU**: ARM Mali-T830 MP1
- **RAM**: 3 GB LPDDR3
- **Internal Storage**: 32 GB eMMC 5.1 (expandable via MicroSD up to 256GB)
- **Battery**: 3300 mAh Li-Ion (functions as an automatic uninterruptible power supply)
- **Operating System**: Android 8.1 Oreo (Samsung Experience UI)
- **Networking**: Wi-Fi 802.11 b/g/n, Wi-Fi Direct, Hotspot, Bluetooth 4.1, 4G LTE

---

## 4. Software Architecture Stack

```
┌───────────────────────────────────────────────────────────┐
│                    INTERNET & CLIENTS                     │
│  (Laptop CLI, Web Browsers, Mobile Apps Anywhere in World)│
└─────────────────────────────┬─────────────────────────────┘
                              │
               Cloudflare Tunnel / Tailscale Mesh
                              │
┌─────────────────────────────▼─────────────────────────────┐
│             ANDROID OPERATING SYSTEM (HOST)               │
│  (Android 8.1 Oreo, Exynos 7870 Octa, 3GB RAM, Battery)   │
│                                                           │
│  ┌─────────────────────────────────────────────────────┐  │
│  │                     TERMUX                          │  │
│  │  - Android CPU Wake-Lock (termux-wake-lock)         │  │
│  │  - OpenSSH Server (Port 8022)                       │  │
│  │  - Termux:Boot Auto-Start System                    │  │
│  │  - msmtp Notification Dispatcher                    │  │
│  │                                                     │  │
│  │  ┌───────────────────────────────────────────────┐  │  │
│  │  │         KALI NETHUNTER (PROOT ARM64)          │  │  │
│  │  │                                               │  │  │
│  │  │   Nginx Reverse Proxy (Port 8080)             │  │  │
│  │  │          │                                    │  │  │
│  │  │          ▼                                    │  │  │
│  │  │   Gunicorn WSGI Server (Port 5000)            │  │  │
│  │  │          │                                    │  │  │
│  │  │          ▼                                    │  │  │
│  │  │   Python 3 Flask API / SQLite3 Database       │  │  │
│  │  │                                               │  │  │
│  │  │   Security & Auditing Tools:                  │  │  │
│  │  │   Nmap (-sT), Hydra, Sqlmap, Tcpdump          │  │  │
│  │  └───────────────────────────────────────────────┘  │  │
│  └─────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────┘
```

---

## 5. Engineering Objectives
1. **Zero Financial Cost**: Utilize 100% free and open-source software (FOSS) and free tiers for tunneling (Cloudflare/Tailscale).
2. **High Availability**: Prevent Android Doze/Deep Sleep from putting server processes to sleep.
3. **Automated Recovery**: Phone can reboot, start all background daemons, connect tunnels, and alert the admin without human intervention.
4. **Security Isolation**: Run rootless inside PRoot so host Android partitions remain protected and tamper-proof.
