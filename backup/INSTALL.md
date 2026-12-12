# Setting up a new laptop (Ubuntu 26.04)

Order: 1) install packages → 2) fonts → 3) `restore.sh archive.tar.gz` → 4) log back into sway.

## 1. apt packages

```bash
sudo apt install \
  sway swayidle swaylock waybar wofi mako-notifier network-manager-gnome \
  grim slurp wl-clipboard brightnessctl playerctl pulseaudio-utils jq \
  xdg-desktop-portal-wlr pipewire pipewire-pulse wireplumber pavucontrol \
  ghostty kitty btop htop byobu fish \
  nautilus firefox gh golang-go \
  gimp vlc mpv obs-studio libreoffice qbittorrent lutris virtualbox \
  dconf-cli fontconfig git curl
```

> `mako` and `nm-applet` are started from `sway/config`, but they are **not installed** on the current laptop —
> install them (as above) or remove the `exec mako` / `exec nm-applet` lines.

## 2. Not installed via apt

| What | How | Where |
|---|---|---|
| Neovim **≥ 0.12** (config uses `vim.pack`) | `nvim-linux-x86_64.tar.gz` tarball from github.com/neovim/neovim/releases | `/opt/nvim-linux-x86_64`, add `/opt/nvim-linux-x86_64/bin` to PATH |
| starship | `curl -sS https://starship.rs/install.sh \| sh` | `/usr/local/bin/starship`, in `~/.zshrc`: `eval "$(starship init zsh)"` |
| uv | `curl -LsSf https://astral.sh/uv/install.sh \| sh` | `~/.local/bin/uv` |
| Rust + rust-analyzer | `curl https://sh.rustup.rs \| sh`, then `rustup component add rust-analyzer` | `~/.cargo/bin` |
| pyright, css-lsp | `sudo npm i -g pyright vscode-langservers-extracted` (needs nodejs/npm) | `/usr/local/bin` |
| lua-language-server | via `:Mason` in nvim (not installed currently) | `~/.local/share/nvim/mason` |
| Telegram | `sudo snap install telegram-desktop` | snap |
| Discord | .deb from discord.com | `/usr/bin/discord` |
| Arduino IDE, ExpressLRS Configurator, QGroundControl, Betaflight | AppImage/.deb from each project's website | e.g. `~/Applications` |

nvim plugins install themselves on first launch (versions are pinned in `nvim/nvim-pack-lock.json`).

## 3. Fonts

Used: **JetBrainsMono Nerd Font (Mono)**, **FiraCode Nerd Font**, JetBrains Mono.

```bash
mkdir -p ~/.local/share/fonts && cd ~/.local/share/fonts
for f in JetBrainsMono FiraCode; do
  curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$f.tar.xz
  tar -xf $f.tar.xz && rm $f.tar.xz
done
fc-cache -f
sudo apt install fonts-jetbrains-mono
```

## 4. Check manually after restoring

- `sway/config`: the touchpad `2362:12305:ASUP1208...` and backlight `brightnessctl -d amdgpu_bl2` are hardware-specific;
  on another laptop check `swaymsg -t get_inputs` and `brightnessctl -l`.
- `gh auth login` (the token isn't backed up without `--with-secrets`); log into Discord again.
- `pulse/` isn't backed up (tied to machine-id).

## What's in the backup

All of `~/.config` except: Discord binaries/caches (only `settings.json` is kept), Electron/Chromium caches,
logs, `vlc.bak`, `go/telemetry`, `pulse`. Without `--with-secrets` these are also excluded: `gh/hosts.yml`,
`anthropic/credentials`, cookies/Local Storage, `evolution`, `goa-1.0`.
dconf settings (GNOME/GTK) are dumped to `backup/dconf-dump.ini`.
