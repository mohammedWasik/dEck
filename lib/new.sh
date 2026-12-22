#!/usr/bin/env bash
# New shell window in the background; the sidebar stays put.
# Rate-limited: pasted text full of "n" must not open a window per letter.
dir=${XDG_RUNTIME_DIR:-/tmp}/deck-$(id -u); mkdir -p "$dir"
exec 7>"$dir/new.lock"; flock -n 7 || exit 0
now=$(date +%s%N); last=$(cat "$dir/new.last" 2>/dev/null || echo 0)
[ $(( (now - last) / 1000000 )) -lt 1500 ] && exit 0
echo "$now" > "$dir/new.last"
tmux new-window -d -c "$HOME"
exit 0
