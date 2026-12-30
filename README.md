# dotfiles

My Linux desktop configs: **sway** (Wayland) as the main setup, **i3** (X11) as an alternative,
plus Neovim, terminals, shell and bar configs, and scripts to back up / restore `~/.config`.

## What's inside

| Path | What |
|---|---|
| `sway/` | Sway config, wallpapers, `layout.sh` (keyboard layout indicator: GB / RU) |
| `waybar/` | Waybar config + `style.css`; `scripts/` — Wi-Fi status/menu (nmcli + wofi), disk usage |
| `wofi/` | App launcher for sway (`$mod+d`) |
| `i3/`, `i3status/` | i3 config and status bar (X11 setup); `i3/scripts/` — bar wrapper with keyboard layout and Wi-Fi status/menu (nmcli + rofi) |
| `i3_arch_setup.bash` | Installs packages and configs for the i3 setup on Arch Linux |
| `rofi/` | App launcher for i3 |
| `picom.conf` | Compositor for i3 |
| `ghostty/`, `kitty/` | Terminals (ghostty is the default `$term` in sway) |
| `nvim/` | Neovim ≥ 0.12 config using `vim.pack`, LSP configs in `nvim/lsp/`. Hotkeys: [nvim/CHEATSHEET.md](nvim/CHEATSHEET.md) |
| `.zshrc` | oh-my-zsh (`git`, `zsh-autosuggestions`) + starship prompt |
| `starship.toml` | Starship prompt config |
| `.tmux.conf` | tmux config |
| `.Xresources` | xterm settings |
| `fontconfig/` | Font settings |
| `backup/` | `backup.sh` / `restore.sh` for the whole `~/.config` + [INSTALL.md](backup/INSTALL.md) |

Font: **JetBrainsMono Nerd Font Mono** (also FiraCode Nerd Font).

## Install

```bash
gh repo clone maksymrusanov/dotfiles && cd dotfiles

# configs that live in ~/.config
cp -r sway waybar wofi ghostty kitty nvim fontconfig ~/.config/   # sway setup
cp -r i3 i3status rofi ~/.config/ && cp picom.conf ~/.config/     # i3 setup (optional)
cp starship.toml ~/.config/

# configs that live in ~
cp .zshrc .tmux.conf .Xresources ~/

chmod +x ~/.config/waybar/scripts/*.sh ~/.config/sway/layout.sh
```

On Arch Linux the whole i3 setup is installed with `./i3_arch_setup.bash`
(existing configs are kept as `*.bak.<date>`).

Packages, fonts and tools not available via apt (Neovim 0.12, starship, uv, LSP servers, …)
are listed in [backup/INSTALL.md](backup/INSTALL.md).

Quick package list:

```bash
# Ubuntu
sudo apt install sway swayidle swaylock waybar wofi mako-notifier network-manager-gnome \
  grim slurp wl-clipboard brightnessctl playerctl jq ghostty kitty zsh tmux
# Arch
sudo pacman -S sway swayidle swaylock waybar wofi mako network-manager-applet \
  grim slurp wl-clipboard brightnessctl playerctl jq ghostty kitty zsh tmux
```

Neovim plugins install themselves on first launch (versions pinned in `nvim/nvim-pack-lock.json`).

> **Hardware-specific:** in `sway/config` the touchpad ID and backlight device (`amdgpu_bl2`) belong to my laptop —
> check yours with `swaymsg -t get_inputs` and `brightnessctl -l`.

## Backup / restore `~/.config`

```bash
backup/backup.sh                  # -> ~/Backups/config-<host>-<date>.tar.gz (no tokens/cookies)
backup/backup.sh --with-secrets   # include gh/anthropic tokens and cookies — keep the archive safe
backup/restore.sh <archive>       # restore; current ~/.config is copied to ~/.config.before-restore-<ts>
```

The backup skips Electron/browser caches, logs and Discord binaries, and dumps dconf (GNOME/GTK) settings to text.
Details: [backup/INSTALL.md](backup/INSTALL.md).
