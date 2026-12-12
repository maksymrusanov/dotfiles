## clone my config files
gh repo clone maksymrusanov/dotfiles && cd dotfiles 
## copy all files to proper folder(/.config)
cp -r i3 i3status rofi fontconfig  nvim kitty ~/.config/
## install all packages
sudo pacman -S  kitty nvim rofi zsh
## config for xterm 
cat nanorc > "$HOME/.Xresources"

## Ubuntu + sway: backup / restore ~/.config
See [backup/INSTALL.md](backup/INSTALL.md) for packages and fonts.
```bash
backup/backup.sh            # -> ~/Backups/config-<host>-<date>.tar.gz
backup/restore.sh <archive> # restore ~/.config from an archive
```
