#!/bin/bash
# ==============================================================================
# Check Server Health, Process Status, and Port Bindings (Ubuntu Container)
# ==============================================================================

echo "=========================================================="
echo " PHONE UBUNTU SERVER - STATUS REPORT"
echo " Timestamp: $(date)"
echo "=========================================================="

echo -e "\n[+] PROCESS HEALTH:"
printf "%-15s %-10s %-10s\n" "SERVICE" "STATUS" "PID(s)"
echo "---------------------------------------"

for svc in nginx gunicorn cloudflared; do
    PIDS=$(pgrep -d ',' -f "$svc" 2>/dev/null || true)
    if [ -n "$PIDS" ]; then
        printf "%-15s \e[32m%-10s\e[0m %-10s\n" "$svc" "RUNNING" "$PIDS"
    else
        printf "%-15s \e[31m%-10s\e[0m %-10s\n" "$svc" "STOPPED" "-"
    fi
done

echo -e "\n[+] ACTIVE LISTENING PORTS:"
if command -v netstat >/dev/null 2>&1; then
    netstat -tln 2>/dev/null | grep -E ':(8080|5000)\b' || echo "No listening services detected on 8080, 5000."
elif command -v ss >/dev/null 2>&1; then
    ss -tln 2>/dev/null | grep -E ':(8080|5000)\b' || echo "No listening services detected on 8080, 5000."
fi

echo -e "\n[+] SYSTEM RESOURCE USAGE:"
free -h 2>/dev/null || head -n 4 /proc/meminfo

echo -e "\n[+] STORAGE UTILIZATION:"
df -h / | tail -n 1
echo "=========================================================="
