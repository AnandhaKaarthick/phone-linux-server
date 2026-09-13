#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Step 3: Install Security, Networking & Programming Tools in Kali Linux
# ==============================================================================

set -e

echo "[+] Installing tools inside Kali Linux environment..."

proot-distro login kali -- /bin/bash -c "
    set -e
    apt update -y && apt upgrade -y

    # Install networking, analysis, and security auditing tools
    apt install -y \
        nmap \
        hydra \
        sqlmap \
        tcpdump \
        netcat-openbsd \
        curl \
        wget \
        net-tools \
        dnsutils \
        whois \
        traceroute \
        git \
        tmux \
        python3 \
        python3-pip \
        python3-venv \
        sudo \
        procps

    echo '[+] Base security tools successfully installed.'
"
