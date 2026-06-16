#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

DOTFILES="$HOME/dotfiles"
BACKUP="$HOME/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

echo "==> Dotfiles installer"

link() {
  local src="$1" dst="$2"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mkdir -p "$BACKUP/$(dirname "${dst#$HOME/}")"
    mv "$dst" "$BACKUP/$(dirname "${dst#$HOME/}")/"
    echo "    backup: $dst -> $BACKUP"
  fi
  if [ -L "$dst" ]; then
    echo "    skip (already linked): $dst"
  else
    ln -sf "$src" "$dst"
    echo "    link: $src -> $dst"
  fi
}

echo "  Linking .vimrc"
link "$DOTFILES/.vimrc" "$HOME/.vimrc"

echo "  Linking .tmux.conf"
link "$DOTFILES/.tmux.conf" "$HOME/.tmux.conf"

echo "  Linking .termux/"
mkdir -p "$HOME/.termux"
for f in "$DOTFILES"/termux/*; do
  name=$(basename "$f")
  link "$f" "$HOME/.termux/$name"
done

echo "  Reloading Termux settings"
termux-reload-settings 2>/dev/null || true

echo ""
echo "Done. Existing files backed up to: $BACKUP"
