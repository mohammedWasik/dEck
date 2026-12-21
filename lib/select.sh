#!/usr/bin/env bash
# Show pane $1 on the right. Arrow/digit moves (nofocus) return at once and coalesce: a background
# worker always ends on the latest target, so fast key repeats never queue up. The list is refreshed
# once, after the swapping has settled (hook refreshes are skipped while the lock is held).
agent=$1; keep=$2
dir=${XDG_RUNTIME_DIR:-/tmp}/deck-$(id -u); mkdir -p "$dir"
echo "$agent" > "$dir/want"
if [ "$keep" = nofocus ]; then
  (
    (
      flock -n 9 || exit 0
      last=""
      while want=$(cat "$dir/want"); [ "$want" != "$last" ]; do
        "$DECK_HOME/deck" swap "$want" nofocus; last=$want
      done
    ) 9>"$dir/lock"
    "$DECK_HOME/deck" refresh
  ) >/dev/null 2>&1 </dev/null &
else
  ( flock 9; "$DECK_HOME/deck" swap "$agent" "$keep" ) 9>"$dir/lock"
  "$DECK_HOME/deck" refresh
fi
exit 0
