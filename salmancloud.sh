#!/data/data/com.termux/files/usr/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

case $1 in
    start)
        echo "🔥 Starting all services..."
        bash ~/.termux/boot/00-salmancloud.sh
        ;;
    stop)
        echo "🛑 Stopping all services..."
        pkill -f bot.py
        pkill -f monitor.sh
        pkill sshd
        echo "✅ Stopped"
        ;;
    restart)
        echo "🔄 Restarting..."
        pkill -f bot.py
        pkill -f monitor.sh
        pkill sshd
        sleep 3
        bash ~/.termux/boot/00-salmancloud.sh
        ;;
    status)
        echo -e "${YELLOW}═══════════════════════════════${NC}"
        echo -e "🔥 SALMANCLOUD STATUS"
        echo -e "${YELLOW}═══════════════════════════════${NC}"
        
        # Bot count
        BOT_COUNT=$(pgrep -f "python.*bot.py" | wc -l)
        if [ $BOT_COUNT -eq 1 ]; then
            echo -e "🤖 Bot: ${GREEN}✅ RUNNING (1)${NC}"
        elif [ $BOT_COUNT -gt 1 ]; then
            echo -e "🤖 Bot: ${RED}❌ DOUBLE ($BOT_COUNT)${NC}"
        else
            echo -e "🤖 Bot: ${RED}❌ STOPPED${NC}"
        fi
        
        # SSH
        if pgrep sshd > /dev/null; then
            echo -e "🔐 SSH: ${GREEN}✅ RUNNING${NC}"
        else
            echo -e "🔐 SSH: ${RED}❌ STOPPED${NC}"
        fi
        
        # Monitor
        if pgrep -f "monitor.sh" > /dev/null; then
            echo -e "📊 Monitor: ${GREEN}✅ RUNNING${NC}"
        else
            echo -e "📊 Monitor: ${RED}❌ STOPPED${NC}"
        fi
        
        # Files - HITUNG SEMUA FILE
        FILES=$(find /sdcard/Uploads -type f 2>/dev/null | wc -l)
        echo -e "📁 Total Files: $FILES"
        
        echo -e "${YELLOW}═══════════════════════════════${NC}"
        ;;
    log)
        tail -f ~/bot.log
        ;;
    files)
        echo "📁 SEMUA FILE DI UPLOADS:"
        echo "══════════════════════════"
        
        # File langsung di Uploads/
        if [ -n "$(ls -A /sdcard/Uploads/ 2>/dev/null | grep -v '^[A-Z]')" ]; then
            echo "📄 Root Uploads:"
            ls -l /sdcard/Uploads/ | grep -v '^d' | awk '{print "  • " $9 " (" $5 " bytes)"}'
        fi
        
        # File di subfolder
        for folder in Foto PDF Video Musik File; do
            if [ -d "/sdcard/Uploads/$folder" ] && [ -n "$(ls -A /sdcard/Uploads/$folder 2>/dev/null)" ]; then
                echo "📁 $folder/:"
                ls -l /sdcard/Uploads/$folder/ | grep -v '^d' | awk '{print "  • " $9 " (" $5 " bytes)"}'
            fi
        done
        
        # Total
        TOTAL=$(find /sdcard/Uploads -type f 2>/dev/null | wc -l)
        echo "══════════════════════════"
        echo "📊 Total: $TOTAL files"
        ;;
    recent)
        echo "📁 5 FILE TERBARU:"
        echo "══════════════════════════"
        find /sdcard/Uploads -type f -printf "%T@ %p\n" 2>/dev/null | sort -nr | head -5 | while read line; do
            file=$(echo "$line" | cut -d' ' -f2-)
            size=$(stat -c%s "$file" 2>/dev/null | numfmt --to=iec)
            echo "  • $(basename "$file") ($size)"
        done
        ;;
    fix)
        echo "🔧 Fixing double bot..."
        pkill -f bot.py
        sleep 2
        cd ~
        python bot.py >> bot.log 2>&1 &
        echo "✅ Fixed"
        ;;
    *)
        echo "Usage: $0 {start|stop|restart|status|log|files|recent|fix}"
        ;;
esac
