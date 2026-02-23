#!/data/data/com.termux/files/usr/bin/bash

LOG="/data/data/com.termux/files/home/boot.log"
echo "===== BOOT $(date) =====" > $LOG

sleep 30

# Matiin semua proses lama
pkill -f bot.py 2>/dev/null
pkill -f monitor.sh 2>/dev/null
pkill sshd 2>/dev/null
pkill -f serveo.net 2>/dev/null
pkill -f tunnel.sh 2>/dev/null
pkill -f http.server 2>/dev/null
sleep 3

# Start SSH
echo "[1] Starting SSH on port 8022..." >> $LOG
sshd
sleep 2

# Start Bot
echo "[2] Starting Bot..." >> $LOG
cd /data/data/com.termux/files/home
nohup python bot.py > bot.log 2>&1 &
sleep 3

# Start Monitor
echo "[3] Starting Monitor..." >> $LOG
nohup bash monitor.sh > monitor.log 2>&1 &

# Start Tunnel
echo "[4] Starting Tunnel..." >> $LOG
nohup bash ~/tunnel.sh > ~/tunnel.log 2>&1 &

# Start Web Server
echo "[5] Starting Web Server on port 8080..." >> $LOG
cd ~/www
nohup python -m http.server 8080 > ~/web.log 2>&1 &

echo "===== BOOT COMPLETE $(date) =====" >> $LOG
