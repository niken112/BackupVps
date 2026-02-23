#!/data/data/com.termux/files/usr/bin/bash

while true; do
    # Hitung jumlah bot yang jalan
    BOT_COUNT=$(pgrep -f "python.*bot.py" | wc -l)
    
    # Kalo lebih dari 1, matiin semua dan start ulang
    if [ $BOT_COUNT -gt 1 ]; then
        echo "[$(date)] Double bot detected ($BOT_COUNT), fixing..." >> ~/monitor.log
        pkill -f bot.py
        sleep 2
        cd ~
        python bot.py >> bot.log 2>&1 &
        termux-notification --title "⚠️ SALMANCLOUD" --content "Double bot fixed" 2>/dev/null
    fi
    
    # Kalo 0, start ulang
    if [ $BOT_COUNT -eq 0 ]; then
        echo "[$(date)] Bot mati, restart..." >> ~/monitor.log
        cd ~
        python bot.py >> bot.log 2>&1 &
        termux-notification --title "⚠️ SALMANCLOUD" --content "Bot restarted" 2>/dev/null
    fi
    
    # Cek SSH
    if ! pgrep sshd > /dev/null; then
        echo "[$(date)] SSH mati, restart..." >> ~/monitor.log
        sshd
    fi
    
    sleep 30
done
