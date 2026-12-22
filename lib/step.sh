#!/usr/bin/env bash
# Move to the next (Down) or previous (Up) row from anywhere, and keep the keyboard in the right pane.
left=$(tmux show -gqv @deck_left); [ -n "$left" ] || exit 0
tmux send-keys -t "$left" "${1:-Down}"            # the sidebar moves its cursor and shows that pane
dir=${XDG_RUNTIME_DIR:-/tmp}/deck-$(id -u); mkdir -p "$dir"
sleep 0.15; exec 8>"$dir/lock"; flock -w 3 8      # wait for the swap to settle
. "$DECK_HOME/lib/lib.sh"
[ -n "$shown" ] && tmux select-pane -t "$shown"
exit 0
