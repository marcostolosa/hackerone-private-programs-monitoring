#!/bin/bash

# Files
PREVIOUS_RESULTS="prev_results.txt"
CURRENT_RESULTS="current_results.txt"
NEW_DISCOVERIES="new_discoveries.txt"
LOG_FILE="log.txt"

# Discord webhook URL
DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/XXXXXXXXXXXXXXXXX/XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"

# Colors
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
RESET="\e[0m"

# Function to log messages
log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Function to send Discord notification (safe JSON encoding)
send_discord() {
    local message="$1"
    if command -v jq >/dev/null 2>&1; then
        payload=$(jq -n --arg c "$message" '{content:$c}')
        curl -s -H "Content-Type: application/json" -X POST --data "$payload" "$DISCORD_WEBHOOK_URL" > /dev/null
    else
        curl -s -X POST "$DISCORD_WEBHOOK_URL" \
             -H "Content-Type: application/x-www-form-urlencoded" \
             --data-urlencode "content=$message" > /dev/null
    fi
}

# Function to show progress bar (updates every 1 min in one line)
progress_bar() {
    local duration=$1
    local interval=60   # update every 60 seconds
    local elapsed=0
    while [ $elapsed -lt $duration ]; do
        percent=$(( 100 * elapsed / duration ))
        filled=$(( percent / 2 ))
        empty=$(( 50 - filled ))
        bar=$(printf "%0.s#" $(seq 1 $filled))
        spaces=$(printf "%0.s-" $(seq 1 $empty))
        # overwrite same line
        printf "\r${YELLOW}Waiting: [%-50s] %3d%%%s" "$bar$spaces" "$percent" "$RESET"
        sleep $interval
        elapsed=$(( elapsed + interval ))
    done
    # final state
    printf "\r${YELLOW}Waiting: [##################################################] 100%%%s\n" "$RESET"
}

# Infinite loop
while true; do
    echo -e "${BLUE}[$(date '+%Y-%m-%d %H:%M:%S')] Starting new scan...${RESET}" | tee -a "$LOG_FILE"

    if ! command -v waybackurls &> /dev/null; then
        echo -e "${RED}Error: waybackurls is not installed!${RESET}"
        send_discord ":x: Error: waybackurls is not installed on the server!"
        exit 1
    fi

    waybackurls hackerone.com 2>>"$LOG_FILE" | grep "embedded_submissions/new" | sort | uniq > "$CURRENT_RESULTS"

    if [ $? -ne 0 ]; then
        echo -e "${RED}Error occurred while running waybackurls.${RESET}"
        send_discord ":x: Error: waybackurls command failed during execution!"
        progress_bar 21600
        continue
    fi

    if [ ! -f "$PREVIOUS_RESULTS" ]; then
        cp "$CURRENT_RESULTS" "$PREVIOUS_RESULTS"
        echo -e "${BLUE}First run: saved initial results.${RESET}"
    else
        NEW_LINKS=$(comm -13 "$PREVIOUS_RESULTS" "$CURRENT_RESULTS")

        if [ ! -z "$NEW_LINKS" ]; then
            COUNT=$(echo "$NEW_LINKS" | wc -l)
            echo -e "${GREEN}Found $COUNT new link(s).${RESET}"

            echo "$NEW_LINKS" >> "$NEW_DISCOVERIES"
            cp "$CURRENT_RESULTS" "$PREVIOUS_RESULTS"

            MESSAGE=":rotating_light: *Detected $COUNT new HackerOne private submission URL(s):*\n$NEW_LINKS"
            send_discord "$MESSAGE"
        else
            echo -e "${RED}No new links found.${RESET}"
        fi
    fi

    echo -e "${BLUE}[$(date '+%Y-%m-%d %H:%M:%S')] Scan finished. Sleeping for One Day...${RESET}"
    echo -e "${YELLOW}Entering wait mode for 24h...${RESET}"
    progress_bar 86400
done
