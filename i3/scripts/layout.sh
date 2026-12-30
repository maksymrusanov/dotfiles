#!/usr/bin/env bash
# Print the active keyboard layout (US / RU).
# "setxkbmap -query" only lists the configured layouts ("us,ru"); the active one
# is visible in the LED mask of "xset -q": bit 0x1000 is set for the second layout.

IFS=, read -ra layouts <<< "$(setxkbmap -query | awk '/^layout:/{print $2}')"
mask=$(xset -q | sed -n 's/.*LED mask: *\([0-9a-fA-F]*\).*/\1/p')

layout="${layouts[0]:-??}"
if (( 0x${mask:-0} & 0x1000 )); then
    layout="${layouts[1]:-$layout}"
fi

echo "${layout^^}"
