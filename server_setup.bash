#!/usr/bin/env bash
# Setup for a headless Linux server (Raspberry Pi / aarch64 or x86_64).
set -euo pipefail

echo "📦 Updating system packages..."
sudo apt update

echo "🧰 Installing base dependencies..."
sudo apt install -y \
  git \
  gh \
  curl \
  wget \
  unzip \
  tar \
  xz-utils \
  build-essential \
  cmake \
  ninja-build \
  pkg-config \
  nodejs \
  npm \
  clang \
  libclang-dev \
  libssl-dev \
  zlib1g-dev \
  ripgrep \
  fd-find \
  fzf \
  jq \
  tmux \
  python3 \
  python3-pip \
  python3-venv \
  python3-dev

# Debian names the fd binary "fdfind"; Telescope / fzf-lua expect "fd".
mkdir -p "$HOME/.local/bin"
ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
if ! grep -q 'HOME/.local/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo "🌳 Installing Tree-sitter CLI (prebuilt, no Rust needed)..."
if ! command -v tree-sitter >/dev/null 2>&1; then
  sudo npm install -g tree-sitter-cli
fi

echo "🧠 Installing Neovim..."
ARCH=$(uname -m)
[[ "$ARCH" == "arm64" ]] && ARCH="aarch64"

case "$ARCH" in
  x86_64)  NVIM_PKG="nvim-linux-x86_64" ;;
  aarch64) NVIM_PKG="nvim-linux-arm64" ;;
  *) echo "❌ Unsupported architecture: $ARCH"; exit 1 ;;
esac

TMP_FILE="$(mktemp /tmp/nvim.XXXXXX.tar.gz)"
curl -fL "https://github.com/neovim/neovim/releases/latest/download/${NVIM_PKG}.tar.gz" -o "$TMP_FILE"
sudo rm -rf /opt/nvim-linux-*
sudo tar -C /opt -xzf "$TMP_FILE"
sudo ln -sf "/opt/${NVIM_PKG}/bin/nvim" /usr/local/bin/nvim
rm -f "$TMP_FILE"

echo "⚙️ Installing dotfiles..."
DOTFILES_DIR="$HOME/dotfiles"
if [[ ! -d "$DOTFILES_DIR" ]]; then
  git clone https://github.com/maksymrusanov/dotfiles_mac.git "$DOTFILES_DIR"
else
  git -C "$DOTFILES_DIR" pull --ff-only
fi

mkdir -p "$HOME/.config"
# Back up an existing real config (not our symlink) before replacing it.
if [[ -e "$HOME/.config/nvim" && ! -L "$HOME/.config/nvim" ]]; then
  BACKUP="$HOME/.config/nvim.bak.$(date +%Y%m%d-%H%M%S)"
  mv "$HOME/.config/nvim" "$BACKUP"
  echo "💾 Old config moved to $BACKUP"
fi
# Symlink so `git pull` in dotfiles updates the config directly.
ln -sfn "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"

echo "🔎 Checking for macOS-specific settings in the config..."
grep -rnE "pbcopy|pbpaste|homebrew|darwin" "$DOTFILES_DIR/nvim" \
  || echo "   none found"

echo
echo "🟢 Versions:"
echo "Node:        $(node --version)"
echo "Python:      $(python3 --version)"
echo "Tree-sitter: $(tree-sitter --version)"
echo "Neovim:      $(nvim --version | head -n 1)"
echo
echo "✅ DONE"
echo
echo "Next steps:"
echo "1. source ~/.bashrc"
echo "2. nvim"
echo "3. :MasonInstall pyright lua-language-server ruff"
echo "4. :TSUpdate"
