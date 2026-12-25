# 04 - Kali NetHunter (Rootless) & PRoot Environment

To run standard Linux software (Nginx, system libraries, security tools) without rooting the phone, we use **PRoot** (`proot-distro`).

---

## 1. Why PRoot / NetHunter Rootless?
- **Rootless Operation**: Standard `chroot` requires Android root privileges (`su`) and unlocked bootloaders. `PRoot` uses Linux `ptrace` system call interception to simulate root access (`root@localhost`) completely within unprivileged user space.
- **Full Kali Repositories**: NetHunter Rootless provides direct access to the entire Kali Rolling repository containing thousands of security auditing, networking, and server packages.

---

## 2. Installation via `proot-distro`
In your Termux terminal:
```bash
# 1. Install proot-distro utility
pkg install proot-distro -y

# 2. Download and extract official Kali Linux ARM64 rootfs
proot-distro install kali

# 3. Log into the Kali container
proot-distro login kali
```
You will be greeted with the Kali root prompt:
```bash
┌──(root㉿localhost)-[~]
└─#
```

---

## 3. The Critical GPG Keyring Fix (Troubleshooting Breakthrough)
During setup, Kali's package signing keys frequently rotate, leading to this common error during `apt update`:
```
W: GPG error: http://http.kali.org/kali kali-rolling InRelease:
The following signatures couldn't be verified because the public key is not available:
NO_PUBKEY ED444FF07D8D0BF6
```
Because standard `curl` or `gpg` commands may not be preinstalled in minimal rootfs images, we developed a Python-based dearmor script that extracts and registers the official Kali key directly:

Inside your Kali container, run:
```bash
# Set DNS first
echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Fetch and convert Kali public key via standard library
python3 << 'EOF'
import urllib.request
import base64

url = 'https://archive.kali.org/archive-key.asc'
response = urllib.request.urlopen(url)
asc_data = response.read().decode()

lines = asc_data.split('\n')
b64_lines = []
in_block = False

for line in lines:
    if '-----BEGIN PGP PUBLIC KEY BLOCK-----' in line:
        in_block = True
        continue
    if '-----END PGP PUBLIC KEY BLOCK-----' in line:
        break
    if in_block and line and not line.startswith('='):
        b64_lines.append(line)

gpg_data = base64.b64decode(''.join(b64_lines))
with open('/etc/apt/trusted.gpg.d/kali-archive-keyring.gpg', 'wb') as f:
    f.write(gpg_data)

print("Keyring successfully written to /etc/apt/trusted.gpg.d/kali-archive-keyring.gpg")
EOF

# Set sources.list
echo "deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware" > /etc/apt/sources.list

# Update package repository cleanly
apt update
```

---

## 4. Installing Security & Networking Utilities
Once the repository is updated cleanly, install your toolkit:
```bash
apt install -y \
    nmap \
    hydra \
    sqlmap \
    tcpdump \
    netcat-openbsd \
    curl \
    wget \
    net-tools \
    git \
    tmux \
    procps \
    python3 \
    python3-pip
```

---

## 5. PRoot Constraints & Workarounds
Because PRoot operates without kernel root capabilities, certain low-level system operations behave differently:

### A. Network Scanning with Nmap
- **Problem**: Raw ICMP/SYN scanning (`nmap -sS`) requires kernel raw sockets (`AF_INET, SOCK_RAW`), and Nmap may also print `setup_target: failed to determine route to 127.0.0.1` because Android restricts `/proc/net/route`.
- **Solution**: Use **TCP Connect Scan** (`-sT`) with `--unprivileged` (and `-Pn` if needed):
  ```bash
  nmap -sT -Pn --unprivileged -p 8022,8080 127.0.0.1
  ```
  This completes the full TCP 3-way handshake via standard userspace sockets.

### B. Systemd & Service Daemons
- **Problem**: `systemctl start <service>` fails with `Cannot start unit with --now when systemd is not running`.
- **Solution**: Start services directly or use process managers:
  ```bash
  # Instead of systemctl start nginx:
  nginx

  # Process management via tmux:
  tmux new-session -d -s web "cd ~/projects && gunicorn --bind 0.0.0.0:5000 app:app"
  ```

### C. Boot Time Queries
- **Problem**: Commands like `ps aux` may display: `ps: Unable to get system boot time`.
- **Solution**: Harmless warning due to restricted `/proc/uptime` access; core process listing still functions normally.
