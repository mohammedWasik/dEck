#!/usr/bin/env bash
# Recover the layout if the pane shown on the right closed (e.g. ctrl-d inside it).
left=$(tmux show -gqv @deck_left); viewer=$(tmux show -gqv @deck_viewer)
alive() { [ -n "$1" ] && [ "$(tmux display -p -t "$1" '#{pane_id}' 2>/dev/null)" = "$1" ]; }   # a dead id prints nothing (exit code is 0)
alive "$left" || exit 0
[ "$(tmux display -p -t "$left" '#{window_panes}')" -ge 2 ] && exit 0
if alive "$viewer"; then
  tmux join-pane -h -d -l 78% -s "$viewer" -t "$left"
else
  v=$(tmux split-window -h -d -l 78% -t "$left" -P -F '#{pane_id}' "stty -echo -icanon; printf '\033[?25l\n  Pick something on the left.\n'; exec sleep infinity")
  tmux set -g @deck_viewer "$v"
fi
exit 0
