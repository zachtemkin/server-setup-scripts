#!/bin/bash

# Set up variables
USER="zach"
SERVICES_DIRECTORY="/home/$USER/services"

# Set up formatting for use later
BOLD='\e[1m'
BOLD_RED='\e[1;31m'
BOLD_GREEN='\e[1;32m'
END_COLOR='\e[0m' # This ends formatting

# Parse CLI arguments
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --service-id) SERVICE_ID="$2"; shift ;;
        *) echo "Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

# Prompt for SERVICE_ID if not set by CLI flag
if [ -z "$SERVICE_ID" ]; then
    read -p "Service ID: " SERVICE_ID
fi

# Function to clean SERVICE_ID
clean_service_id() {
    echo "$1" | tr -d '\r'
}

# Clean SERVICE_ID
SERVICE_ID=$(clean_service_id "$SERVICE_ID")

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
SETUP_LOG_FILE="$SERVICES_DIRECTORY/$SERVICE_ID/setup-log.json"
if [ -f "$SETUP_LOG_FILE" ]; then
    DOMAIN_NAME=$(jq -r '.domain' "$SETUP_LOG_FILE" | sed 's|https://||')
    if [ -z "$DOMAIN_NAME" ] || [ "$DOMAIN_NAME" == "null" ]; then
        echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot find domain name in setup-log.json"
        exit 1
    else
        echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Found domain name $DOMAIN_NAME in setup-log.json "
    fi
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot find file setup-log.json"
    exit 1
fi

# Stop and delete pm2 process
if pm2 delete "$SERVICE_ID"; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Stopped and removed $SERVICE_ID from pm2"
    pm2 save
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot stop or remove $SERVICE_ID from pm2"
fi

# Remove entry from ecosystem.config.js
ECOSYSTEM_FILE="/home/$USER/ecosystem.config.js"
if node -e "
try {
  const fs = require('fs');
  const filePath = '$ECOSYSTEM_FILE';
  if (!fs.existsSync(filePath)) process.exit(0);
  let config = require(filePath);
  config.apps = config.apps.filter(a => a.name !== '$SERVICE_ID');
  fs.writeFileSync(filePath, 'module.exports = ' + JSON.stringify(config, null, 2) + ';\n');
} catch(e) { console.error(e.message); process.exit(1); }
"; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Removed $SERVICE_ID from ecosystem.config.js"
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot remove $SERVICE_ID from ecosystem.config.js"
fi

# Disable site in Apache
if sudo a2dissite $DOMAIN_NAME > /dev/null; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Disabled site in Apache"
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot disable site in Apache"
fi

# Delete Apache config file
if sudo rm -f /etc/apache2/sites-available/$DOMAIN_NAME.conf && sudo rm -f /etc/apache2/sites-available/$DOMAIN_NAME-le-ssl.conf; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Deleted Apache config files"
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot delete Apache config files"
fi

# Delete site directory
if sudo rm -r $SERVICES_DIRECTORY/$SERVICE_ID/; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Deleted site directory"
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot delete site directory"
fi

# Reload Apache
if sudo service apache2 reload; then
    echo -e "${BOLD_GREEN}SUCCESS${END_COLOR} Reloaded Apache"
else
    echo -e "${BOLD_RED}FAILED${END_COLOR} Cannot reload Apache"
fi

# Show confirmation messages depending on optional steps
echo -e "\n------------------------------------"
echo -e "--------------- ${BOLD}DONE${END_COLOR} ---------------"
echo -e "------------------------------------ \n"
echo -e "${BOLD_RED}*** $SERVICE_ID is now removed! ***${END_COLOR}\n"
echo -e " "
