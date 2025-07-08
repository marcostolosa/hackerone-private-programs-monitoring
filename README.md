# HackerOne Private Programs Monitor

A simple Bash script to monitor **private HackerOne programs** by utilizing the Wayback Machine. This script detects newly discovered private submission URLs automatically.

---

## 🔍 What Does This Script Do?

- Fetches all archived URLs from `hackerone.com` via the [waybackurls](https://github.com/tomnomnom/waybackurls) tool.
- Filters only the URLs containing `/embedded_submissions/new` — these are typically links to new private programs.
- Compares the current fetched URLs with previous ones.
- If new links are found, it prints them and appends them to a file named `new_discoveries.txt`.
- Otherwise, it reports that no new links were found.

---

## 📦 Files

- `monitor.sh` — The main Bash script.
- `README.md` — This documentation file.

---

## ⚙️ Requirements

- **waybackurls**  
  Install via:
  ```bash
  go install github.com/tomnomnom/waybackurls@latest
  ```

or visit: [https://github.com/tomnomnom/waybackurls](https://github.com/tomnomnom/waybackurls)

---

## 🚀 Usage

1. **Clone the repository:**

   ```bash
   git clone https://github.com/Ibraheem7304/hackerone-private-programs-monitor.git
   cd hackerone-private-programs-monitor
   ```

2. **Run the script:**

   ```bash
   bash monitor.sh
   ```

3. **Check the output:**

   * New discovered private submission links will appear in your terminal.
   * They will also be saved in `new_discoveries.txt`.

---

## 📝 Notes

* This technique is not new; many researchers have manually used `waybackurls` to monitor private programs.
* The real value here is **automation** — the script runs instantly and informs you of new private programs as soon as they appear.
* You can easily integrate this with a cron job or notification system for real-time alerts.

---

## 📚 Related Writeup

Full write-up with explanation and real-life usage:
👉 [Read on Medium](https://medium.com/@Ibraheem0x49/monitor-private-hackerone-programs-using-wayback-machine-how-i-caught-a-high-severity-bug-on-day-01bc94373115)
