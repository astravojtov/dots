#!/usr/bin/env bash
set -euo pipefail

# Apply dotfiles from this repo.
# Run from anywhere: ./install.sh

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing foot config..."
mkdir -p "$HOME/.config/foot"
cp "$DOTS_DIR/foot/foot.ini" "$HOME/.config/foot/foot.ini"

echo "==> Installing tmux config..."
cp "$DOTS_DIR/tmux/.tmux.conf" "$HOME/.tmux.conf"

echo "==> Installing vim config..."
cp "$DOTS_DIR/vim/.vimrc" "$HOME/.vimrc"

echo "==> Installing fzf bash config..."
FZF_MARKER="# fzf: file picker with preview, open selected file in vim"
if [ -f "$HOME/.bashrc" ] && grep -Fq "$FZF_MARKER" "$HOME/.bashrc"; then
  echo "    fzf function already present in ~/.bashrc, skipping."
else
  printf '\n' >> "$HOME/.bashrc"
  cat "$DOTS_DIR/bash/fzf.bash" >> "$HOME/.bashrc"
  echo "    added fv() to ~/.bashrc"
fi

# Reload tmux config if a tmux server is running
if command -v tmux >/dev/null 2>&1 && tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.tmux.conf" || true
  echo "==> tmux config reloaded (running sessions)."
fi

echo "Done."
echo "Notes:"
echo " - Restart foot to apply foot.ini changes."
echo " - Run 'source ~/.bashrc' (or open a new shell) to use fv()."
echo " - Restart vim to apply .vimrc changes."
