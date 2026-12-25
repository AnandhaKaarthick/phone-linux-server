#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Step 1: Initialize Termux Environment
# Execute on phone in fresh Termux terminal.
# ==============================================================================

set -e

echo "[+] Initializing Termux on Android..."

# 1. Request Android Storage Permission
echo "[*] Requesting storage permission... (Tap 'Allow' on phone screen)"
termux-setup-storage

# 2. Acquire Wake Lock immediately
termux-wake-lock
echo "[+] CPU wake lock acquired."

# 3. Update core repositories and package manager
echo "[*] Updating package index..."
pkg update -y && pkg upgrade -y

# 4. Install essential packages
echo "[*] Installing baseline packages (openssh, proot-distro, tmux, curl, wget, git)..."
pkg install -y openssh termux-api net-tools curl wget git proot-distro tmux nano jq ca-certificates

# 5. Configure SSH User Password
echo "--------------------------------------------------------"
echo "Set a password for your Termux SSH user ($(whoami)):"
echo "--------------------------------------------------------"
passwd

# 6. Start SSH server and print connection details
sshd
IP=$(ip route 2>/dev/null | grep src | awk '{print $NF}' | head -n 1)
echo "========================================================"
echo " Termux Base Setup Complete!"
echo " User: $(whoami)"
echo " Phone IP: $IP"
echo " Port: 8022"
echo ""
echo " Connect from your laptop with:"
echo "   ssh $(whoami)@${IP:-<phone-ip>} -p 8022"
echo "========================================================"
