#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Step 2: Install Kali NetHunter (Rootless) and apply GPG Keyring Fix
# ==============================================================================

set -e

echo "[+] Starting Kali NetHunter Rootless Setup..."

# 1. Check if proot-distro is installed
if ! command -v proot-distro &> /dev/null; then
    echo "[*] Installing proot-distro..."
    pkg install -y proot-distro
fi

# 2. Install Kali Linux rootfs via proot-distro
if ! proot-distro list | grep -q "kali.*installed"; then
    echo "[*] Downloading and configuring Kali Linux rootfs..."
    proot-distro install kali
else
    echo "[*] Kali distribution is already installed."
fi

# 3. Configure DNS and Fix GPG Keyring inside Kali
echo "[*] Applying DNS resolvers and Kali archive keyring fix..."

proot-distro login kali -- /bin/bash -c "
    set -e
    echo 'nameserver 8.8.8.8' > /etc/resolv.conf
    echo 'nameserver 8.8.4.4' >> /etc/resolv.conf

    # Ensure python3 is available to safely decode gpg key if curl/wget fail
    apt-get update --allow-insecure-repositories || true
    apt-get install -y --allow-unauthenticated python3 ca-certificates gnupg || true

    # Download latest official Kali archive key and dearmor
    echo '[*] Installing official Kali archive keyring...'
    python3 -c \"
import urllib.request
import base64

url = 'https://archive.kali.org/archive-key.asc'
try:
    response = urllib.request.urlopen(url)
    asc_data = response.read().decode()
    lines = asc_data.split('\\n')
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
    print('Official Kali GPG key successfully saved.')
except Exception as e:
    print(f'Error downloading key: {e}')
\"

    # Set proper repositories in sources.list
    echo 'deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware' > /etc/apt/sources.list

    # Update package index with valid signature
    apt-get update
    echo '[+] Kali package repository updated cleanly!'
"

echo "========================================================"
echo " Kali Linux Installation & GPG Keyring Fix Complete!"
echo " Enter your Kali container at any time with:"
echo "   proot-distro login kali"
echo "========================================================"
