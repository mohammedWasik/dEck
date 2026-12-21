#!/usr/bin/env bash
# Open dEck. Outside tmux: start/attach session "deck". Inside tmux: turn the current pane into dEck;
# a dEck open somewhere else is closed first (its panes go home), so `deck` always opens right where you typed it.
self=$DECK_HOME/deck
if [ -z "${TMUX:-}" ]; then
  tmux has-session -t deck 2>/dev/null && exec tmux attach -t deck
  exec tmux new-session -s deck -n dEck "$self sidebar"
fi
left=$(tmux show -gqv @deck_left)
if [ -n "$left" ] && [ "$(tmux display -p -t "$left" '#{pane_id}' 2>/dev/null)" = "$left" ]; then
  [ "$(tmux display -p -t "$left" '#{window_id}')" = "$(tmux display -p -t "$TMUX_PANE" '#{window_id}')" ] && exit 0   # already here
  "$self" close
  for _ in $(seq 1 20); do [ -z "$(tmux show -gqv @deck_left)" ] && break; sleep 0.1; done
fi
"$DECK_HOME/lib/sidebar.sh" inplace
