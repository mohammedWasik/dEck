#!/usr/bin/env bash
# Put the pane shown on the right back in its own window.
. "$DECK_HOME/lib/lib.sh"
[ -n "$shown" ] && [ -n "$viewer" ] || exit 0
vw=$(tmux display -p -t "$viewer" '#{window_id}')
tmux swap-pane -d -s "$shown" -t "$viewer" 2>/dev/null &&
  [ "$(tmux show -wqv -t "$vw" @deck_wasauto)" = 1 ] && tmux set -w -t "$vw" automatic-rename on
exit 0
