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

# Reload tmux config if a tmux server is running
if command -v tmux >/dev/null 2>&1 && tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.tmux.conf" || true
  echo "==> tmux config reloaded (running sessions)."
fi

echo "Done."
echo "Note: restart foot to apply foot.ini changes."
