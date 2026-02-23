#!/data/data/com.termux/files/usr/bin/bash

LOG="/data/data/com.termux/files/home/tunnel.log"
SUB="salmancloud"

while true; do
    echo "[$(date)] Starting tunnel..." >> $LOG
    autossh -M 0 \
        -o ServerAliveInterval=10 \
        -o ServerAliveCountMax=2 \
        -o ExitOnForwardFailure=yes \
        -o ConnectTimeout=5 \
        -o StrictHostKeyChecking=no \
        -R $SUB:22:localhost:8022 \
        -R $SUB:80:localhost:8080 \
        serveo.net >> $LOG 2>&1
    sleep 3
done
