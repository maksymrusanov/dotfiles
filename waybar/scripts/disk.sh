#!/usr/bin/env bash

read -r total used free percent <<< "$(df -h --output=size,used,avail,pcent / | tail -1)"

free_percent=$((100 - ${percent%\%}))

printf '{"text":"DISK:%s%%","tooltip":"Total: %s\\nFree: %s (%s%%)\\nUsed: %s"}\n' \
    "$free_percent" "$total" "$free" "$free_percent" "$used"
