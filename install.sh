#!/usr/bin/env bash
# Link `deck` into ~/.local/bin and source deck.tmux.conf from ~/.tmux.conf.
set -e
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p ~/.local/bin; ln -sf "$here/deck" ~/.local/bin/deck
grep -qF "$here/deck.tmux.conf" ~/.tmux.conf 2>/dev/null || printf '\n# dEck sidebar\nsource-file %s/deck.tmux.conf\n' "$here" >> ~/.tmux.conf
echo "dEck installed: run 'deck' (needs tmux and fzf)"
