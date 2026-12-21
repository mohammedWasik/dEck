#!/usr/bin/env bash
# Hook target: reload the sidebar list (F5). Skipped while a swap is running; the swap refreshes once when it settles.
dir=${XDG_RUNTIME_DIR:-/tmp}/deck-$(id -u); mkdir -p "$dir"
exec 8>"$dir/lock"; flock -n 8 || exit 0
left=$(tmux show -gqv @deck_left)
[ -n "$left" ] && [ "$(tmux display -p -t "$left" '#{pane_id}' 2>/dev/null)" = "$left" ] && tmux send-keys -t "$left" F5
exit 0
