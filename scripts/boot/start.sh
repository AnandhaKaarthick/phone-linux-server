#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Phone Linux Server - Automated Boot Sequence
# Triggered automatically upon device power-on via Termux:Boot.
# Runs Ubuntu Nginx inside a persistent tmux session so `proot --kill-on-exit`
# keeps background web processes alive.
# ==============================================================================

LOG_FILE="$HOME/boot.log"
echo "[+] Boot sequence started at $(date)" > "$LOG_FILE"

# 1. Acquire Android CPU Wake Lock to prevent deep sleep
termux-wake-lock
echo "[+] CPU wake lock active." >> "$LOG_FILE"

# 2. Start OpenSSH Server in Termux (Port 8022)
if ! pgrep -x "sshd" >/dev/null 2>&1; then
    sshd
    echo "[+] OpenSSH server started on port 8022." >> "$LOG_FILE"
else
    echo "[*] OpenSSH server already active." >> "$LOG_FILE"
fi

# 3. Wait briefly for network stack initialization
sleep 5

# 4. Launch Ubuntu Production Server inside a persistent tmux session
#    (--kernel 3.18.91 keeps Go/cloudflared futex syscalls compatible on 3.18 kernels)
if ! tmux has-session -t ubuntu-web 2>/dev/null; then
    tmux new-session -d -s ubuntu-web "proot-distro login ubuntu --kernel 3.18.91 -- /root/bin/start-server.sh"
    echo "[+] Started ubuntu-web tmux session (Nginx :8080)." >> "$LOG_FILE"
else
    echo "[*] ubuntu-web tmux session already active." >> "$LOG_FILE"
fi

echo "[+] Boot sequence complete at $(date)" >> "$LOG_FILE"
