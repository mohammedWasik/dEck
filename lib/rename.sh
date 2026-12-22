#!/usr/bin/env bash
# Rename the tmux window that holds pane $1 (works for any program, not just Claude).
pane=$1
# one prompt at a time, and not again right after one (a paste must not stack prompts)
dir=${XDG_RUNTIME_DIR:-/tmp}/deck-$(id -u); mkdir -p "$dir"
exec 7>"$dir/rename.lock"; flock -n 7 || exit 0
[ -n "$pane" ] || exit 0
. "$DECK_HOME/lib/lib.sh"
if [ "$pane" = "$shown" ]; then win=$(tmux display -p -t "$viewer" '#{window_id}'); else win=$(tmux display -p -t "$pane" '#{window_id}' 2>/dev/null); fi
[ -n "$win" ] || exit 0
old=$(tmux display -p -t "$win" '#{window_name}')
printf '\n'
IFS= read -r -e -i "$old" -p "  rename › " new || exit 0
[ -n "$new" ] && [ "$new" != "$old" ] || exit 0
tmux rename-window -t "$win" -- "$new"
tmux set -w -t "$win" automatic-rename off
tmux set -w -t "$win" @deck_wasauto 0      # keep the name when a pane is put back
"$DECK_HOME/deck" refresh
exit 0
