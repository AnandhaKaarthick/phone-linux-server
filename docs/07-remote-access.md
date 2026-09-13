# 07 - Remote Access & Global Tunneling

A server is only useful if you can access it anywhere — from your home, college classroom, or mobile data — without being restricted by router firewalls, NAT, or changing IP addresses.

---

## 1. The Networking Problem: CGNAT & Private IPs
When connected to home Wi-Fi or mobile hotspots:
- Your phone receives a **Private IP** (e.g., `192.168.1.150` or `10.44.153.44`).
- Mobile cellular carriers use **Carrier-Grade NAT (CGNAT)**, meaning multiple devices share one public IP. You cannot open ports on cellular carriers or institutional Wi-Fi networks (which also enforce client isolation).
- **Solution**: Outbound reverse tunneling. The phone server initiates an outbound encrypted connection to a public edge relay, which routes incoming user traffic back through the established tunnel.

---

## 2. Comparison of Remote Access Solutions

| Solution | Best For | Pros | Limitations | Card Required? |
| :--- | :--- | :--- | :--- | :--- |
| **Cloudflare Tunnel** | **Public Websites & APIs** | Free HTTPS, automatic SSL certificates, DDoS protection, permanent URLs | Web traffic easiest; SSH requires `cloudflared` client on laptop | **NO** |
| **Tailscale (Mesh VPN)** | **Private Admin & SSH** | Direct private IP (`100.x.y.z`), full encrypted mesh, zero configuration | Requires Tailscale app on all connecting devices | **NO** |
| **Ngrok** | **Quick HTTP Demos** | Popular, instant public URL | Free tier requires credit card for TCP/SSH tunnels; random URL changes on restart | **YES (for SSH)** |
| **Bore (`bore.pub`)** | **Lightweight SSH Relay** | Tiny single binary, simple syntax | Public relay port changes per restart unless hosting private server | **NO** |
| **Pinggy.io / Serveo** | **Zero Install Tunnels** | Run directly via standard `ssh` client | Free sessions expire after 60 minutes | **NO** |

---

## 3. Recommended Approach #1: Cloudflare Quick Tunnels (Public Web)
Cloudflare's `cloudflared` CLI provides instant, secure public HTTPS URLs without owning a domain or providing a payment method.

### 1. Download `cloudflared` on Phone
Inside Kali or Termux:
```bash
wget https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-arm
sudo mv cloudflared-linux-arm /usr/local/bin/cloudflared
sudo chmod +x /usr/local/bin/cloudflared
```

### 2. Expose Local Server
```bash
cloudflared tunnel --url http://localhost:8080
```
In the terminal output, look for the generated URL:
```
+--------------------------------------------------------------------------------------------+
|  Your quick Tunnel has been created! Visit it at (it may take some time to be reachable):  |
|  https://leaf-locale-architect-alias.trycloudflare.com                                     |
+--------------------------------------------------------------------------------------------+
```
Anyone in the world can now open this HTTPS URL to view your phone's web server!

---

## 4. Recommended Approach #2: Tailscale VPN (Private SSH & Admin)
Tailscale creates a secure peer-to-peer WireGuard mesh network connecting your phone, laptop, and PC into a single virtual LAN.

### The PRoot Issue & The Android Fix
- **Attempting in PRoot / Termux CLI**: Running `tailscaled` inside PRoot fails because Android restricts unprivileged Linux containers from creating virtual network adapters (`/dev/net/tun`).
- **The Solution**: Install the official **Tailscale App from Google Play / F-Droid directly on the Android host**:
  1. Install Tailscale on your Samsung J7 Prime phone.
  2. Sign in (e.g., with Google or GitHub).
  3. Install Tailscale on your Windows laptop and sign in with the **same account**.
  4. Both devices will appear on your Tailscale admin console and receive static `100.x.y.z` IPs.

### SSHing Across Networks
From your laptop (anywhere in the world):
```powershell
ssh u0_a176@100.x.y.z -p 8022
```
No port forwarding, no public exposure, completely secure!

---

## 5. Temporary SSH Tunnels (Bore & Pinggy)
When you need quick external SSH access without installing Tailscale:

### Via Bore (`bore.pub`):
```bash
# In Termux:
bore local 8022 --to bore.pub
# Gives: bore.pub:54321
```
Connect from PC:
```bash
ssh u0_a176@bore.pub -p 54321
```

### Via Pinggy (Zero Installation):
```bash
ssh -p 443 -R0:localhost:8022 a.pinggy.io
```
Follow the output instructions to SSH directly through Pinggy's encrypted bridge.
