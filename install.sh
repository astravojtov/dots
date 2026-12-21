#!/usr/bin/env bash
set -euo pipefail

# Apply dotfiles from this repo.
# Run from anywhere: ./install.sh

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing wezterm config..."
mkdir -p "$HOME/.config/wezterm"
cp "$DOTS_DIR/wezterm/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua"
cp "$DOTS_DIR/wezterm/wezterm.lua" "$HOME/.wezterm.lua"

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

echo "Done."
echo "Notes:"
echo " - Restart wezterm (or reload config) to apply wezterm.lua changes."
echo " - Run 'source ~/.bashrc' (or open a new shell) to use fv()."
echo " - Restart vim to apply .vimrc changes."
