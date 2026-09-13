#!/bin/bash
# ==============================================================================
# Check Server Health, Process Status, and Port Bindings
# ==============================================================================

echo "=========================================================="
echo " PHONE LINUX SERVER - STATUS REPORT"
echo " Timestamp: $(date)"
echo "=========================================================="

echo -e "\n[+] PROCESS HEALTH:"
printf "%-15s %-10s %-10s\n" "SERVICE" "STATUS" "PID(s)"
echo "---------------------------------------"

for svc in nginx gunicorn sshd cloudflared; do
    PIDS=$(pgrep -d ',' -f "$svc" 2>/dev/null || true)
    if [ -n "$PIDS" ]; then
        printf "%-15s \e[32m%-10s\e[0m %-10s\n" "$svc" "RUNNING" "$PIDS"
    else
        printf "%-15s \e[31m%-10s\e[0m %-10s\n" "$svc" "STOPPED" "-"
    fi
done

echo -e "\n[+] ACTIVE LISTENING PORTS:"
if command -v netstat &> /dev/null; then
    netstat -tulpn 2>/dev/null | grep -E ':(8022|8080|5000)\b' || echo "No listening services detected on 8022, 8080, 5000."
elif command -v ss &> /dev/null; then
    ss -tln 2>/dev/null | grep -E ':(8022|8080|5000)\b' || echo "No listening services detected on 8022, 8080, 5000."
fi

echo -e "\n[+] SYSTEM RESOURCE USAGE:"
free -h 2>/dev/null || cat /proc/meminfo | head -n 4

echo -e "\n[+] STORAGE UTILIZATION:"
df -h / | tail -n 1
echo "=========================================================="
