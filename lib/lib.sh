# Derive the dEck state from tmux itself: whatever sits beside the sidebar and is not the placeholder is "shown";
# the placeholder then occupies that pane's original slot.
left=$(tmux show -gqv @deck_left); viewer=$(tmux show -gqv @deck_viewer); shown=""
if [ -n "$left" ] && [ -n "$viewer" ]; then
  occ=$(tmux list-panes -t "$left" -F '#{pane_id}' 2>/dev/null | grep -vx -e "$left" -e "$viewer" | head -1)
  if [ -n "$occ" ] && [ "$(tmux display -p -t "$viewer" '#{window_id}' 2>/dev/null)" != "$(tmux display -p -t "$left" '#{window_id}')" ]; then
    shown=$occ
    otab=$(tmux display -p -t "$viewer" '#{window_index}:#{window_name}')
    oloc=$(tmux display -p -t "$viewer" '#{session_name}:#{window_index}.#{pane_index}')
  fi
fi
