#!/bin/bash

# Set up variables
USER="zach"
APPS_DIRECTORY="/home/$USER/full-stack-apps"

# Set up formatting for use later
BOLD='\e[1m'
BOLD_RED='\e[1;31m'
BOLD_GREEN='\e[1;32m'
BOLD_CYAN='\e[1;36m'
END_COLOR='\e[0m' # This ends formatting

# Parse CLI arguments
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --app-id) APP_ID="$2"; shift ;;
        *) echo "Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

# Prompt for APP_ID if not set by CLI flag
if [ -z "$APP_ID" ]; then
    read -p "App ID: " APP_ID
fi

# Function to clean APP_ID
clean_app_id() {
    echo "$1" | tr -d '\r'
}

# Clean APP_ID
APP_ID=$(clean_app_id "$APP_ID")

# Prompt for sudo password, unless sudo works without one
if sudo -kn true 2>/dev/null; then
    SUDO_NEEDS_PASSWORD=false
    SUDO_PASSWORD=""
else
    SUDO_NEEDS_PASSWORD=true
    read -s -p "Enter sudo password: " SUDO_PASSWORD
    echo
fi

# Function to keep sudo session alive
keep_sudo_alive() {
    while true; do
        echo "$SUDO_PASSWORD" | sudo -S -v > /dev/null 2>&1
        sleep 60
    done
}

echo " "

# Initial check to see if the provided password is correct
if ! echo "$SUDO_PASSWORD" | sudo -kS echo > /dev/null 2>&1; then
    echo -e "${BOLD_RED}FAILED${END_COLOR} Password incorrect"
    echo " "
    exit 1
fi

if [ "$SUDO_NEEDS_PASSWORD" = true ]; then
    # Start the keep-alive function in the background
    keep_sudo_alive &
    SUDO_KEEP_ALIVE_PID=$!

    # Make sure to kill the keep-alive process on exit
    trap 'kill $SUDO_KEEP_ALIVE_PID' EXIT

    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Password correct"
else
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} sudo works without a password"
fi

# Find the DOMAIN_NAME from setup-log.json
SETUP_LOG_FILE="$APPS_DIRECTORY/$APP_ID/setup-log.json"
if [ -f "$SETUP_LOG_FILE" ]; then
    DOMAIN_NAME=$(jq -r '.domain' "$SETUP_LOG_FILE" | sed 's|https://||')
    if [ -z "$DOMAIN_NAME" ] || [ "$DOMAIN_NAME" == "null" ]; then
        echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot find domain name in setup-log.json"
        exit 1
    else
        echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Found domain name $DOMAIN_NAME in setup-log.json"
    fi
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot find file setup-log.json"
    exit 1
fi

# Install node modules
if cd $APPS_DIRECTORY/$APP_ID && npm install --no-save; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Installed node modules"
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot install node modules"
fi

# Build app for production
if cd $APPS_DIRECTORY/$APP_ID && npm run build; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Built app for production"
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot build app for production"
fi

# Restart node process with pm2
if pm2 restart "$APP_ID"; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Restarted node process with pm2"
    pm2 save
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot restart node process with pm2"
fi

# Reload Apache
if sudo service apache2 reload; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Reloaded Apache"
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot reload Apache"
fi

# Show confirmation messages
echo -e "\n------------------------------------"
echo -e "--------------- ${BOLD}DONE${END_COLOR} ---------------"
echo -e "------------------------------------ \n"
echo -e "${BOLD_CYAN}*** $APP_ID has been restarted! ***${END_COLOR}\n"
echo -e " "
