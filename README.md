# HackerOne Private Programs Monitoring

This repository contains a **Bash script** that continuously monitors HackerOne for newly discovered private submission URLs and sends real-time alerts to Discord via a webhook.

## ✨ Features

* **Automated Monitoring**: Uses `waybackurls` to scan HackerOne for URLs.
* **Change Detection**: Compares results with previous scans and detects only *new* URLs.
* **Discord Integration**: Sends notifications to a Discord channel using a webhook with safe JSON encoding.
* **Color-Coded Output**:

  * ✅ Green: New links found
  * ❌ Red: No new links / errors
  * 🔵 Blue: Informational messages (script start, finish, etc.)
  * 🟡 Yellow: Waiting mode with progress bar
* **Progress Bar**: Displays a live progress bar that updates every minute, showing how much of the waiting period (24 hours) has elapsed.
* **Logging**: All events are logged to `log.txt` for auditing.

## 🛠 Requirements

* `bash`
* `waybackurls`
* `jq` (optional, for safe JSON encoding)
* `curl`

## 🚀 Usage

1. Clone the repository:

   ```bash
   git clone https://github.com/yourusername/h1-monitor.git
   cd h1-monitor
   ```

2. Make the script executable:

   ```bash
   chmod +x monitor.sh
   ```

3. Run the script:

   ```bash
   ./monitor.sh
   ```

The script will:

* Start a scan
* Detect new private submission URLs
* Send a Discord notification
* Wait for 24 hours before running again (with progress bar)

## ⚙️ Configuration

* Update the following variables in the script as needed:

  ```bash
  PREVIOUS_RESULTS="prev_results.txt"
  CURRENT_RESULTS="current_results.txt"
  NEW_DISCOVERIES="new_discoveries.txt"
  LOG_FILE="log.txt"

  DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/your_webhook_here"
  ```

## 📂 Files

* `monitor.sh` → Main monitoring script
* `prev_results.txt` → Stores previous scan results
* `current_results.txt` → Stores current scan results
* `new_discoveries.txt` → Stores all discovered new links
* `log.txt` → Script logs

## ⚠️ Disclaimer

I am **not a professional programmer**, just someone who knows a bit of Bash scripting and built this tool to automate monitoring. If you can improve the script or add new features, I’d be happy to see your contributions!

🔗 **Feel free to fork this project, submit pull requests, or open issues to suggest improvements!**
