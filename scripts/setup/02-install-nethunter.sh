#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Step 2: Install Kali NetHunter (Rootless) for Security Tooling & Fix Keyring
# ==============================================================================

set -e

echo "[+] Starting Kali NetHunter Rootless Setup (Security Lab)..."

# 1. Install NetHunter Rootless if not already present in ~/kali-armhf
if ! command -v nh >/dev/null 2>&1; then
    echo "[*] Downloading NetHunter Rootless installer..."
    pkg install -y wget proot
    wget -O ~/install-nethunter-termux https://offs.ec/2MceZWr
    chmod +x ~/install-nethunter-termux
    ~/install-nethunter-termux
    rm -f ~/kali-nethunter-rootfs-minimal-*.tar.xz
else
    echo "[*] NetHunter (nh) is already installed."
fi

# 2. Configure DNS and sync GPG Keyring inside Kali
echo "[*] Applying DNS resolvers and syncing Kali archive keyring..."

nh -r '
    set -e
    echo "nameserver 8.8.8.8" > /etc/resolv.conf
    echo "nameserver 8.8.4.4" >> /etc/resolv.conf

    mkdir -p /usr/share/keyrings /etc/apt/trusted.gpg.d

    apt-get update --allow-insecure-repositories || true
    apt-get install -y --allow-unauthenticated python3 ca-certificates gnupg || true

    echo "[*] Installing official Kali archive keyring..."
    python3 -c "
import urllib.request, base64
url = \"https://archive.kali.org/archive-key.asc\"
asc_data = urllib.request.urlopen(url).read().decode()
b64_lines = []
in_block = False
for line in asc_data.splitlines():
    if \"-----BEGIN PGP PUBLIC KEY BLOCK-----\" in line:
        in_block = True
        continue
    if \"-----END PGP PUBLIC KEY BLOCK-----\" in line:
        break
    if in_block and line and not line.startswith(\"=\"):
        b64_lines.append(line)
gpg_data = base64.b64decode(\"\".join(b64_lines))
for path in (\"/etc/apt/trusted.gpg.d/kali-archive-keyring.gpg\", \"/usr/share/keyrings/kali-archive-keyring.gpg\"):
    with open(path, \"wb\") as f:
        f.write(gpg_data)
print(\"Official Kali GPG key synced to trusted.gpg.d and /usr/share/keyrings.\")
"
    apt-get update
    echo "[+] Kali package repository updated cleanly!"
'

echo "========================================================"
echo " Kali NetHunter Security Lab Setup Complete!"
echo " Enter your Kali security lab at any time with:"
echo "   nh"
echo "========================================================"
