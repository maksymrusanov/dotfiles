#!/usr/bin/env bash
# Back up ~/.config to a tar.gz (without Electron/browser caches).
# Usage: backup.sh [--with-secrets] [destination_dir]
#   default destination: ~/Backups; secrets (gh/anthropic tokens, cookies) are NOT included.
set -euo pipefail

WITH_SECRETS=0
if [[ "${1:-}" == "--with-secrets" ]]; then WITH_SECRETS=1; shift; fi
DEST="${1:-$HOME/Backups}"
STAMP="$(date +%Y-%m-%d_%H%M)"
OUT="$DEST/config-$(hostname)-$STAMP.tar.gz"
mkdir -p "$DEST"

# dconf (GNOME/GTK settings) is a binary db — dump it as text
if command -v dconf >/dev/null; then
  dconf dump / > "$HOME/.config/backup/dconf-dump.ini"
fi

# only settings.json is needed from Discord
[[ -f "$HOME/.config/discord/settings.json" ]] && \
  cp "$HOME/.config/discord/settings.json" "$HOME/.config/backup/discord-settings.json"

EXCLUDES=(
  # Chromium/Electron caches (discord, ExpressLRS, Arduino IDE ...)
  --exclude='*/Cache' --exclude='*/Code Cache' --exclude='*/GPUCache'
  --exclude='*/GPUPersistentCache' --exclude='*/DawnGraphiteCache'
  --exclude='*/DawnWebGPUCache' --exclude='*/Crashpad' --exclude='*/blob_storage'
  --exclude='*/Service Worker' --exclude='*/Session Storage' --exclude='*/Shared Dictionary'
  --exclude='*/SharedStorage*' --exclude='*/DIPS*' --exclude='*/VideoDecodeStats'
  --exclude='*/*ShaderCache' --exclude='*/GraphiteDawnCache' --exclude='*/Dictionaries'
  --exclude='*/Singleton*' --exclude='*/Trust Tokens*'
  --exclude='.config/discord'                   # 2.8G of binaries; settings.json is saved separately
  --exclude='.config/ExpressLRS Configurator/firmwares'
  --exclude='.config/vlc.bak'
  --exclude='*.log' --exclude='*/logs'
  --exclude='.config/go/telemetry'
  --exclude='.config/pulse'                     # tied to hardware/machine-id
)
if [[ $WITH_SECRETS -eq 0 ]]; then
  EXCLUDES+=(
    --exclude='.config/gh/hosts.yml'            # GitHub token
    --exclude='.config/anthropic/credentials'
    --exclude='*/Cookies*' --exclude='*/Local Storage'   # Discord sessions etc.
    --exclude='.config/evolution' --exclude='.config/goa-1.0'
  )
fi

tar -C "$HOME" -czf "$OUT" "${EXCLUDES[@]}" .config
echo "Done: $OUT ($(du -h "$OUT" | cut -f1))"
if [[ $WITH_SECRETS -eq 1 ]]; then echo "WARNING: the archive contains tokens — keep it somewhere safe."; fi
