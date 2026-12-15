#!/bin/bash

CPU_LIMIT=80
MEM_LIMIT=80
DISK_LIMIT=80
PROCESS_LIMIT=300

LOG_FILE="health_alerts.log"

send_alert() {
    message="$(date '+%Y-%m-%d %H:%M:%S') ALERT: $1"
    echo "$message"
    echo "$message" >> "$LOG_FILE"
}

echo "Checking system health..."
echo "-------------------------"

idle=$(vmstat 1 2 | tail -1 | awk '{print $15}')
cpu_usage=$((100 - idle))

echo "CPU usage    : $cpu_usage%"
if [ "$cpu_usage" -gt "$CPU_LIMIT" ]; then
    send_alert "CPU usage is high: $cpu_usage% (limit $CPU_LIMIT%)"
fi

mem_usage=$(free | awk '/Mem:/ {printf "%d", $3/$2 * 100}')

echo "Memory usage : $mem_usage%"
if [ "$mem_usage" -gt "$MEM_LIMIT" ]; then
    send_alert "Memory usage is high: $mem_usage% (limit $MEM_LIMIT%)"
fi

disk_usage=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

echo "Disk usage   : $disk_usage%"
if [ "$disk_usage" -gt "$DISK_LIMIT" ]; then
    send_alert "Disk usage is high: $disk_usage% (limit $DISK_LIMIT%)"
fi

process_count=$(ps -e --no-headers | wc -l)

echo "Processes    : $process_count"
if [ "$process_count" -gt "$PROCESS_LIMIT" ]; then
    send_alert "Too many processes running: $process_count (limit $PROCESS_LIMIT)"
fi

echo "-------------------------"
echo "Done. Alerts (if any) are saved in $LOG_FILE"
