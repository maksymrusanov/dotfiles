#!/usr/bin/env bash
# Print the current Wi-Fi network and signal strength.

info=$(nmcli -t -f ACTIVE,SIGNAL,SSID dev wifi list --rescan no 2>/dev/null | grep -m1 '^yes:')

if [[ -n "$info" ]]; then
    IFS=: read -r _ signal ssid <<< "${info//\\:/$'\x01'}"
    echo "WIFI:${ssid//$'\x01'/:} ${signal}%"
else
    echo "WIFI:down"
fi
