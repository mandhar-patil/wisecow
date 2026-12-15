#!/bin/bash

TIMEOUT=10                      # seconds to wait for a reply
LOG_FILE="app_status.log"

if [ -z "$1" ]; then
    echo "Please give a URL."
    echo "Usage: $0 <url>"
    exit 1
fi

URL="$1"

status_code=$(curl -k -s -o /dev/null -w "%{http_code}" --max-time "$TIMEOUT" "$URL")

if [ "$status_code" -ge 200 ] && [ "$status_code" -lt 400 ]; then
    status="UP"
    reason="Application is working fine"
elif [ "$status_code" -eq 000 ]; then
    status="DOWN"
    reason="No response (server not reachable or timed out)"
elif [ "$status_code" -ge 400 ] && [ "$status_code" -lt 500 ]; then
    status="DOWN"
    reason="Client error (page not found or access denied)"
else
    status="DOWN"
    reason="Server error (application has crashed or is broken)"
fi

message="$(date '+%Y-%m-%d %H:%M:%S') | $URL | HTTP $status_code | $status | $reason"
echo "$message"
echo "$message" >> "$LOG_FILE"

if [ "$status" = "UP" ]; then
    exit 0
else
    exit 1
fi
