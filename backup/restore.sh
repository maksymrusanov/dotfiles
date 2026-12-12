#!/usr/bin/env bash
# Restore ~/.config from a backup.sh archive.
# Usage: restore.sh archive.tar.gz
set -euo pipefail
ARCHIVE="${1:?usage: restore.sh archive.tar.gz}"

if [[ -d "$HOME/.config" ]]; then
  SAVE="$HOME/.config.before-restore-$(date +%s)"
  echo "Copying current ~/.config to $SAVE"
  cp -a "$HOME/.config" "$SAVE"
fi

tar -C "$HOME" -xzf "$ARCHIVE"
if [[ -f "$HOME/.config/backup/discord-settings.json" ]]; then
  mkdir -p "$HOME/.config/discord"
  cp -n "$HOME/.config/backup/discord-settings.json" "$HOME/.config/discord/settings.json"
fi
chmod +x "$HOME/.config/waybar/scripts/"*.sh "$HOME/.config/sway/layout.sh" "$HOME/.config/backup/"*.sh 2>/dev/null || true

if [[ -f "$HOME/.config/backup/dconf-dump.ini" ]] && command -v dconf >/dev/null; then
  read -rp "Load dconf settings (GNOME/GTK)? [y/N] " a
  [[ "$a" == [yY] ]] && dconf load / < "$HOME/.config/backup/dconf-dump.ini"
fi

systemctl --user daemon-reload || true
systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null || true
echo "Done. Log back into sway. For fonts/packages see ~/.config/backup/INSTALL.md"
