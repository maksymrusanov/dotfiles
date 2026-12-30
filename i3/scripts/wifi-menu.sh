#!/usr/bin/env bash
# Pick a Wi-Fi network in rofi and connect to it.

ssids=()
secured=()
menu=()
declare -A seen

while IFS=: read -r signal security ssid; do
    ssid=${ssid//$'\x01'/:}
    [[ -z "$ssid" || -n "${seen[$ssid]:-}" ]] && continue
    seen[$ssid]=1
    ssids+=("$ssid")
    secured+=("$security")
    menu+=("$ssid ($signal%)")
done < <(nmcli -t -f SIGNAL,SECURITY,SSID dev wifi list | sed 's/\\:/\x01/g')

if [[ ${#menu[@]} -eq 0 ]]; then
    notify-send "Wi-Fi" "No networks found"
    exit 1
fi

# -format i returns the row index, so SSIDs never have to be parsed back
i=$(printf '%s\n' "${menu[@]}" | rofi -dmenu -i -no-custom -format i -p "WiFi")
[[ -z "$i" || "$i" == -1 ]] && exit
ssid=${ssids[$i]}

if nmcli -g NAME connection show | sed 's/\\:/:/g' | grep -Fxq -- "$ssid"; then
    out=$(nmcli connection up id "$ssid" 2>&1)
elif [[ -z "${secured[$i]}" ]]; then
    out=$(nmcli dev wifi connect "$ssid" 2>&1)
else
    password=$(rofi -dmenu -password -p "Password: $ssid" < /dev/null)
    [[ -z "$password" ]] && exit
    out=$(nmcli dev wifi connect "$ssid" password "$password" 2>&1)
fi

status=$?

if [[ $status -eq 0 ]]; then
    notify-send "Wi-Fi" "Connected: $ssid"
else
    notify-send -u critical "Wi-Fi" "$out"
fi
