#!/usr/bin/env bash
# fzf transform helper: jump to the first row in tmux window $1 and show it.
i=0
while IFS=$'\t' read -r k pane _; do
  i=$((i + 1))
  [ "$k" = "$1" ] && { echo "clear-query+pos($i)+execute-silent($DECK_HOME/deck select $pane nofocus)"; exit 0; }
done < <("$DECK_HOME/deck" list)
