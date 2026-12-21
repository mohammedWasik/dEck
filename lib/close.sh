#!/usr/bin/env bash
# Close dEck: put the pane shown on the right back in its own window, then tear dEck down.
"$DECK_HOME/deck" restore
left=$(tmux show -gqv @deck_left); viewer=$(tmux show -gqv @deck_viewer)
if [ "$(tmux show -gqv @deck_inplace)" = 1 ]; then
  touch "${XDG_RUNTIME_DIR:-/tmp}/deck-$(id -u)/closing"          # the sidebar loop exits and your shell prompt returns
  [ -n "$viewer" ] && tmux kill-pane -t "$viewer" 2>/dev/null
else
  [ -n "$left" ] && tmux kill-window -t "$(tmux display -p -t "$left" '#{window_id}' 2>/dev/null)" 2>/dev/null
fi
exit 0
