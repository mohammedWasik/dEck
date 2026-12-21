#!/usr/bin/env bash
# Rows for every pane, sorted by window number. Tab-separated:
# 1 window#, 2 pane id, 3 pid, 4 kind, 5 display, 6 location, 7 tab
# wait for any swap in flight, so the list never shows a half-moved layout
lockfile=${XDG_RUNTIME_DIR:-/tmp}/deck-$(id -u)/lock; mkdir -p "${lockfile%/*}"
exec 8>"$lockfile"; flock -w 2 8
"$DECK_HOME/deck" heal
. "$DECK_HOME/lib/lib.sh"
skip="$left $viewer"
# Optional: Claude status dots, if the tmux-claude-hatch plugin is installed.
agents=${DECK_AGENT_LIST:-$HOME/.tmux/plugins/tmux-claude-hatch/scripts/picker.sh}
{
  [ -x "$agents" ] && "$agents" --list 2>/dev/null | sed $'s/^/A\t/'
  tmux list-panes -a -F $'S\t#{pane_id}\t#{pane_current_command}\t#{session_name}:#{window_index}.#{pane_index}\t#{window_index}:#{window_name}'
} | awk -F'\t' -v OFS='\t' -v s="$shown" -v t="${otab:-}" -v l="${oloc:-}" -v skip="$skip" '
  BEGIN { esc = sprintf("%c", 27); n = split(skip, sk, " "); for (i = 1; i <= n; i++) bad[sk[i]] = 1 }
  $1 == "A" { dot = substr($6, 1, index($6, esc "[0m") + 3)
              if (index(dot, "[32m")) sub(/\[32m/, "[31m", dot); else if (index(dot, "[31m")) sub(/\[31m/, "[32m", dot)
              ad[$3] = dot; apid[$3] = $4; next }
  $1 == "S" && !($2 in bad) {
    pane = $2; loc = $4; tab = $5
    if (pane == s && s != "") { loc = l; tab = t }
    gsub(/ +$/, "", tab); split(tab, w, ":")
    if (pane in ad) { kind = "agent"; pid = apid[pane]; dot = ad[pane]; info = "" }
    else            { kind = "pane";  pid = "";         dot = esc "[38;5;245m●" esc "[0m"; info = $3 }
    printf "%d\t%s\t%s\t%s\t%s %s %s\t%s\t%s\n", w[1], pane, pid, kind, dot, tab, info, loc, tab
  }' | sort -s -t$'\t' -k1,1n -k6,6
