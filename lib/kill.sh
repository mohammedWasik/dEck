#!/usr/bin/env bash
# Kill the selected plain pane (kind "pane"); agents are left alone (ctrl-x kills those).
pane=$1; kind=$2
[ "$kind" = pane ] || exit 0
[ "$(tmux display -p -t "$pane" '#{pane_id}' 2>/dev/null)" = "$pane" ] || exit 0
"$DECK_HOME/deck" restore
tmux kill-pane -t "$pane"
exit 0
