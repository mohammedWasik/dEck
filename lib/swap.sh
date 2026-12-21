#!/usr/bin/env bash
# (synchronous worker) Show pane $1 in the right-hand slot of the dEck window.
agent=$1; keep=$2
[ -n "$agent" ] && [ "$(tmux display -p -t "$agent" '#{pane_id}' 2>/dev/null)" = "$agent" ] || exit 0
. "$DECK_HOME/lib/lib.sh"
[ -z "$viewer" ] && exit 0
[ "$(tmux display -p -t "$agent" '#{window_id}')" = "$(tmux display -p -t "$left" '#{window_id}')" ] && [ "$agent" != "$shown" ] && exit 0
if [ "$shown" = "$agent" ]; then [ "$keep" = nofocus ] || tmux select-pane -t "$agent"; exit 0; fi
"$DECK_HOME/deck" restore
aw=$(tmux display -p -t "$agent" '#{window_id}')   # freeze its name: the placeholder would rename it
tmux set -w -t "$aw" @deck_wasauto "$(tmux display -p -t "$aw" '#{automatic-rename}')"
tmux set -w -t "$aw" automatic-rename off
tmux swap-pane -d -s "$agent" -t "$viewer" || exit 0
[ "$keep" = nofocus ] || tmux select-pane -t "$agent"
exit 0
