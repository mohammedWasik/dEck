#!/usr/bin/env bash
# Window-change hook: $1 = 1 when the new window is dEck. Refresh it on entry, restore the shown pane on exit.
if [ "$1" = 1 ]; then tmux send-keys -t "$(tmux show -gqv @deck_left)" F5; else "$DECK_HOME/deck" restore; fi
exit 0
