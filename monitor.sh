#!/bin/bash

# Files
PREVIOUS_RESULTS="prev_results.txt"
CURRENT_RESULTS="current_results.txt"
NEW_DISCOVERIES="new_discoveries.txt"
LOG_FILE="log.txt"

# Discord webhook URL (replace this placeholder)
DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/xxxxxxxxxxx/xxxxxxxxxxx"

# Function to log messages
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Function to send Discord notification
send_discord() {
    local message="$1"
    curl -s -H "Content-Type: application/json" \
         -X POST \
         -d "{\"content\": \"$message\"}" \
         "$DISCORD_WEBHOOK_URL" > /dev/null
}

# Infinite loop
while true; do
    log "Starting new scan..."

    # Check if waybackurls is installed
    if ! command -v waybackurls &> /dev/null; then
        log "Error: waybackurls is not installed!"
        send_discord ":x: Error: waybackurls is not installed on the server!"
        exit 1
    fi

    # Run waybackurls and filter the result
    waybackurls hackerone.com 2>>"$LOG_FILE" | grep "embedded_submissions/new" | sort | uniq > "$CURRENT_RESULTS"

    if [ $? -ne 0 ]; then
        log "Error occurred while running waybackurls."
        send_discord ":x: Error: waybackurls command failed during execution!"
        sleep 21600
        continue
    fi

    # First run setup
    if [ ! -f "$PREVIOUS_RESULTS" ]; then
        cp "$CURRENT_RESULTS" "$PREVIOUS_RESULTS"
        log "First run: saved initial results."
    else
        # Compare results
        NEW_LINKS=$(comm -13 "$PREVIOUS_RESULTS" "$CURRENT_RESULTS")

        if [ ! -z "$NEW_LINKS" ]; then
            COUNT=$(echo "$NEW_LINKS" | wc -l)
            log "Found $COUNT new link(s)."

            # Save new links
            echo "$NEW_LINKS" >> "$NEW_DISCOVERIES"
            cp "$CURRENT_RESULTS" "$PREVIOUS_RESULTS"

            # Send Discord message
            MESSAGE=":rotating_light: *Detected $COUNT new HackerOne private submission URL(s):*\n$NEW_LINKS"
            send_discord "$MESSAGE"
        else
            log "No new links found."
        fi
    fi

    log "Scan finished. Sleeping for 6 hours..."
    sleep 21600
done
