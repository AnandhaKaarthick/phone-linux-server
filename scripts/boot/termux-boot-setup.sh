#!/data/data/com.termux/files/usr/bin/sh
# ==============================================================================
# Helper to install start.sh into Termux:Boot directory
# ==============================================================================

BOOT_DIR="$HOME/.termux/boot"
START_SCRIPT="$(cd "$(dirname "$0")" && pwd)/start.sh"

echo "[*] Setting up Termux:Boot integration..."

mkdir -p "$BOOT_DIR"

if [ -f "$START_SCRIPT" ]; then
    cp "$START_SCRIPT" "$BOOT_DIR/start.sh"
    chmod +x "$BOOT_DIR/start.sh"
    echo "[+] Successfully installed start.sh into $BOOT_DIR/start.sh"
    echo "[+] Make sure Termux:Boot app is installed from F-Droid and opened once."
else
    echo "[-] Error: $START_SCRIPT not found!"
    exit 1
fi
