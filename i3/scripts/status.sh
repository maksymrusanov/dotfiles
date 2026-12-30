#!/usr/bin/env bash
# status_command for i3bar: i3status + keyboard layout (left) + Wi-Fi (right).
# A click on the Wi-Fi block opens wifi-menu.sh.

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

add_blocks() {
    local line prefix body layout wifi='' next=0
    # replace the i3status header to enable click events
    read -r line
    echo '{"version":1,"click_events":true}'

    while IFS= read -r line; do
        # data lines look like "[{...},{...}]" or ",[{...},{...}]"
        if [[ "$line" != *'['*']' ]]; then
            echo "$line"
            continue
        fi
        prefix=${line%%\[*}
        body=${line#*\[}
        body=${body%]}

        if (( SECONDS >= next )); then
            wifi=$("$DIR/wifi.sh" | jq -Rc '{name: "wifi", full_text: .}')
            next=$((SECONDS + 5))
        fi
        layout=$("$DIR/layout.sh")
        echo "${prefix}[{\"name\":\"layout\",\"full_text\":\"$layout\"},$body,$wifi]"
    done
}

i3status | add_blocks &
bar_pid=$!
trap 'kill "$bar_pid" 2>/dev/null' EXIT

# i3bar sends clicks to stdin, one JSON object per line
while read -r click; do
    if [[ "$click" == *'"name":"wifi"'* ]]; then
        "$DIR/wifi-menu.sh" < /dev/null > /dev/null 2>&1 &
    fi
done
