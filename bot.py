#!/data/data/com.termux/files/usr/bin/python
import os
import subprocess
from datetime import datetime
from telegram.ext import Updater, CommandHandler, MessageHandler, Filters
from telegram import ParseMode

TOKEN = "8335578149:AAFjKlJdvWtV-l2TqmW-v5-OyuHUi6b8r6s"

def run_cmd(cmd):
    try:
        return subprocess.check_output(cmd, shell=True, stderr=subprocess.STDOUT, timeout=5).decode().strip()
    except:
        return "Error"

def start(update, context):
    update.message.reply_text(
        "🔥 *SalmanCloud Bot* 🔥\n\n"
        "📤 Kirim FILE, FOTO, VIDEO, MUSIK\n\n"
        "/files - List file\n"
        "/status - Cek server\n"
        "/url - Dapat URL\n"
        "/ssh - Info SSH",
        parse_mode=ParseMode.MARKDOWN
    )

def list_files(update, context):
    try:
        base = "/sdcard/Uploads"
        folders = ["Foto", "Video", "Musik", "File"]
        msg = "📁 *FILE DI SalmanCloud:*\n"
        total = 0
        
        for folder in folders:
            path = f"{base}/{folder}"
            if os.path.exists(path):
                files = os.listdir(path)
                if files:
                    msg += f"\n📂 *{folder}:* {len(files)} file\n"
                    for f in files[-3:]:
                        size = os.path.getsize(f"{path}/{f}") // 1024
                        msg += f"  • {f} ({size} KB)\n"
                    total += len(files)
        
        root_files = [f for f in os.listdir(base) if os.path.isfile(f"{base}/{f}")]
        if root_files:
            msg += f"\n📂 *Root:* {len(root_files)} file\n"
            for f in root_files[-3:]:
                size = os.path.getsize(f"{base}/{f}") // 1024
                msg += f"  • {f} ({size} KB)\n"
            total += len(root_files)
        
        msg += f"\n📊 *Total: {total} files*\n🌐 https://salmancloud.serveo.net/Uploads/"
        update.message.reply_text(msg, parse_mode=ParseMode.MARKDOWN)
    except Exception as e:
        update.message.reply_text(f"❌ Error: {str(e)}")

def status(update, context):
    ssh = "✅" if "sshd" in run_cmd("ps aux | grep sshd") else "❌"
    tunnel = "✅" if "serveo.net" in run_cmd("ps aux | grep serveo.net") else "❌"
    total = sum(len(files) for _, _, files in os.walk("/sdcard/Uploads"))
    ip = run_cmd("curl -s ip.sb") or run_cmd("curl -s icanhazip.com") or "Error"
    
    update.message.reply_text(
        f"📊 *SalmanCloud Status*\n"
        f"SSH: {ssh}\nTunnel: {tunnel}\nFiles: {total}\nIP: {ip}\n⏰ {datetime.now().strftime('%H:%M:%S')}\n\n"
        f"🌎 https://salmancloud.serveo.net",
        parse_mode=ParseMode.MARKDOWN
    )

def url(update, context):
    update.message.reply_text(
        "🌐 *SalmanCloud URL*\n"
        "https://salmancloud.serveo.net\n"
        "📁 Uploads: https://salmancloud.serveo.net/Uploads/",
        parse_mode=ParseMode.MARKDOWN
    )

def ssh_info(update, context):
    update.message.reply_text(
        "🔐 *SSH Access*\n"
        "`ssh -J serveo.net u0_a226@salmancloud`",
        parse_mode=ParseMode.MARKDOWN
    )

def handle_file(update, context):
    msg = update.message.reply_text("📥 Downloading...")
    try:
        os.makedirs("/sdcard/Uploads", exist_ok=True)
        if update.message.document:
            file = update.message.document
            folder = "File"
        elif update.message.photo:
            file = update.message.photo[-1]
            folder = "Foto"
        elif update.message.video:
            file = update.message.video
            folder = "Video"
        elif update.message.audio:
            file = update.message.audio
            folder = "Musik"
        else:
            return
        
        os.makedirs(f"/sdcard/Uploads/{folder}", exist_ok=True)
        filename = getattr(file, 'file_name', f"{folder}_{int(datetime.now().timestamp())}.file")
        new_file = context.bot.get_file(file.file_id)
        path = f"/sdcard/Uploads/{folder}/{filename}"
        new_file.download(path)
        size = os.path.getsize(path) // 1024
        msg.edit_text(f"✅ {folder}: {filename} ({size} KB)")
    except Exception as e:
        msg.edit_text(f"❌ Error: {str(e)[:50]}")

def main():
    updater = Updater(TOKEN, use_context=True)
    dp = updater.dispatcher
    dp.add_handler(CommandHandler("start", start))
    dp.add_handler(CommandHandler("files", list_files))
    dp.add_handler(CommandHandler("status", status))
    dp.add_handler(CommandHandler("url", url))
    dp.add_handler(CommandHandler("ssh", ssh_info))
    dp.add_handler(MessageHandler(Filters.document | Filters.photo | Filters.video | Filters.audio, handle_file))
    
    print("🤖 Bot updated!")
    updater.start_polling()
    updater.idle()

if __name__ == "__main__":
    main()
