#!/usr/bin/env bash
# The left pane: pane list on the left, clicking one shows it in the right pane.
D="$DECK_HOME/deck"
mode=${1:-window}   # "inplace": runs in the pane you typed `deck` in and hands the shell back when closed
closing=${XDG_RUNTIME_DIR:-/tmp}/deck-$(id -u)/closing; mkdir -p "${closing%/*}"; rm -f "$closing"
[ "$mode" = inplace ] && tmux set -g @deck_inplace 1 || tmux set -gu @deck_inplace
tmux set -w -t "$TMUX_PANE" @deck_window 1
tmux set -g @deck_left "$TMUX_PANE"
jump=(); for n in 0 1 2 3 4 5 6 7 8 9; do jump+=(--bind "$n:transform($D jump $n)"); done
while true; do
  v=$(tmux show -gqv @deck_viewer)
  if [ -z "$v" ] || [ "$(tmux display -p -t "$v" '#{pane_id}' 2>/dev/null)" != "$v" ]; then
    "$D" restore
    v=$(tmux split-window -h -d -l 78% -t "$TMUX_PANE" -P -F '#{pane_id}' "stty -echo -icanon; printf '\033[?25l\n  Pick something on the left.\n'; exec sleep infinity")
    tmux set -g @deck_viewer "$v"
  fi
  "$D" list | fzf --ansi --delimiter='\t' --with-nth=5 --reverse --cycle --no-sort --no-input --wrap --wrap-sign="  " \
    --header=$'Explorer\n ' --footer=$'ctrl-n → new shell\ndel → kill shell\nctrl-r → rename window\nend → close dEck' \
    --bind="enter:execute-silent($D select {2})" \
    --bind="left-click:execute-silent($D select {2})" \
    --bind="up:up+execute-silent($D select {2} nofocus)" \
    --bind="down:down+execute-silent($D select {2} nofocus)" \
    "${jump[@]}" \
    --bind="ctrl-n:execute-silent($D new)+reload($D list)" \
    --bind="ctrl-r:execute($D rename {2})+reload-sync($D list)" \
    --bind="delete:execute-silent($D kill {2} {4})+reload($D list)" \
    --bind="esc:ignore" --bind="end:execute-silent($D close)+abort" \
    --bind="f5:reload-sync($D list)" \
    --bind="ctrl-x:ignore" >/dev/null
  [ -e "$closing" ] && break
  sleep 0.2
done
tmux set -gu @deck_left; tmux set -gu @deck_viewer; tmux set -gu @deck_inplace; tmux set -wu -t "$TMUX_PANE" @deck_window
