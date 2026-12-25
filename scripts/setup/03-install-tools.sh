#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Step 3: Install Security & Networking Tools in Kali NetHunter (nh)
# ==============================================================================

set -e

echo "[+] Installing security tools inside Kali NetHunter (nh)..."

nh -r '
    set -e
    apt-get update -y && apt-get upgrade -y

    # Install networking, analysis, and security auditing tools
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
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
        procps

    echo "[+] Security tools successfully installed in Kali."
'
