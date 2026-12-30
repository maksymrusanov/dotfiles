#!/usr/bin/env bash
# Setup for an Arch Linux desktop with i3 (X11).
# Usage: git clone the dotfiles repo, then run ./i3_arch_setup.bash from it.
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

if ! command -v pacman >/dev/null 2>&1; then
  echo "❌ pacman not found: this script is for Arch Linux"
  exit 1
fi
if [[ $EUID -eq 0 ]]; then
  echo "❌ Run as a regular user, not root (sudo is used where needed)"
  exit 1
fi

PACKAGES=(
  # i3 and X11
  i3-wm i3status i3lock xss-lock dex rofi picom feh maim xclip xdotool redshift
  xorg-server xorg-xinit xorg-xrandr xorg-xset xorg-setxkbmap xorg-xrdb
  # network, sound, brightness, notifications
  networkmanager network-manager-applet
  pipewire pipewire-pulse wireplumber libpulse pavucontrol playerctl
  brightnessctl dunst libnotify jq psmisc
  # terminal and shell
  kitty zsh tmux starship htop
  # development
  base-devel git github-cli curl unzip neovim nodejs npm
  python python-pip uv ripgrep fd fzf tree-sitter-cli
  # apps used in i3/config
  nautilus chromium telegram-desktop
  # fonts and icons
  noto-fonts noto-fonts-emoji ttf-jetbrains-mono
  ttf-jetbrains-mono-nerd ttf-firacode-nerd papirus-icon-theme
)

echo "📦 Updating the system and installing packages..."
# No --noconfirm: pacman may ask about conflicts (e.g. pulseaudio -> pipewire-pulse)
sudo pacman -Syu --needed "${PACKAGES[@]}"

echo "🌐 Enabling NetworkManager..."
if systemctl is-active --quiet NetworkManager; then
  sudo systemctl enable NetworkManager
elif systemctl is-active --quiet systemd-networkd \
  || systemctl is-active --quiet dhcpcd \
  || systemctl is-active --quiet iwd; then
  echo "⚠️ Another network service is running, NetworkManager was NOT enabled."
  echo "   Disable the other one, then: sudo systemctl enable --now NetworkManager"
else
  sudo systemctl enable --now NetworkManager
fi

echo "🐚 Installing oh-my-zsh and plugins..."
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh "$HOME/.oh-my-zsh"
fi
ZSH_PLUGINS="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"
if [[ ! -d "$ZSH_PLUGINS/zsh-autosuggestions" ]]; then
  git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_PLUGINS/zsh-autosuggestions"
fi

echo "📦 Installing TPM..."
if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi

echo "⚙️ Installing dotfiles..."
# Copy $1 from the repo to $2; an existing different version is kept as *.bak.<date>
install_config() {
  local src="$DOTFILES_DIR/$1" dst="$2"
  if [[ -e "$dst" || -L "$dst" ]]; then
    diff -rq "$src" "$dst" >/dev/null 2>&1 && return 0
    mv "$dst" "$dst.bak.$STAMP"
    echo "💾 Old $dst moved to $dst.bak.$STAMP"
  fi
  cp -r "$src" "$dst"
}

mkdir -p "$HOME/.config" "$HOME/Pictures"
for name in i3 i3status rofi picom.conf kitty nvim fontconfig starship.toml; do
  install_config "$name" "$HOME/.config/$name"
done
for name in .zshrc .tmux.conf .Xresources; do
  install_config "$name" "$HOME/$name"
done
chmod +x "$HOME/.config/i3/scripts/"*.sh

if [[ ! -e "$HOME/.xinitrc" ]]; then
  echo "exec i3" > "$HOME/.xinitrc"
fi

fc-cache -f

echo
echo "🟢 Versions:"
i3 --version
nvim --version | head -n 1
echo
echo "✅ DONE"
echo
echo "Next steps:"
echo "1. chsh -s /usr/bin/zsh"
echo "2. log in again and run: startx"
echo "3. tmux -> prefix + I"
echo "4. i3/config: check the monitor names (xrandr), i3status/config: the battery number"
