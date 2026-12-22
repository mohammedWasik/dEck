# dEck

**A file-explorer-style sidebar for tmux.** Every window and pane you have open is listed on the left; click one and it opens on the right, the way VS Code opens a file. Run one command, `deck`, and it opens right where you typed it.

![dEck overview](docs/overview.png)

It works with anything that runs in a terminal: shells, editors, logs, `pacman` updates, config files. If you use [Claude Code](https://claude.com/claude-code), deck also shows a coloured status dot per session, but nothing depends on it.

> **Made with Claude.** This project was built in collaboration with Claude (Anthropic). Read the code before you run it, as you would with any script.

## Why

When you keep a handful of long-running things open, `Ctrl+b w` and window numbers stop being enough. dEck gives you one always-visible list, a live view of whatever you pick, and no extra window to remember.

## Features

- **One command.** Type `deck` in any pane. That pane becomes the list, and a viewer appears next to it. `End` puts everything back and returns your shell.
- **Open by click, arrow or number.** Click a row, move with ↑/↓, or press `0`–`9` to jump to that window.
- **Nothing restarts.** Picking a row swaps the live pane into the viewer; leaving puts it back. Your sessions keep running.
- **Status at a glance.** A coloured dot per Claude Code session (optional, see below). Plain shells get a grey dot.
- **Auto-refresh.** The list updates when windows or panes are created, closed, renamed or moved.
- **Self-healing.** Closing the pane shown on the right (even with `Ctrl+D`) rebuilds the layout instead of leaving you with a broken screen.
- **Small.** About 20 MB of memory and no polling. It only works when you press a key or tmux changes something.

![a session waiting for you](docs/needs-you.png)

## Requirements

- tmux (tested with 3.8)
- [fzf](https://github.com/junegunn/fzf) (tested with 0.75)
- bash, awk and `flock` (util-linux)

## Install

```bash
git clone git@github.com:mohammedWasik/dEck.git ~/deck
~/deck/install.sh
```

`install.sh` does two things: it links `deck` into `~/.local/bin`, and it adds one `source-file` line to `~/.tmux.conf`. Make sure `~/.local/bin` is on your `PATH`, then reload tmux:

```bash
tmux source-file ~/.tmux.conf
```

## Use

Inside tmux, type:

```bash
deck
```

Outside tmux, `deck` starts (or attaches to) a tmux session called `deck`.

Typing `deck` again in another window moves dEck there. Typing it inside dEck itself does nothing.

![a plain shell on the right](docs/shell.png)

### Keys

| Key | Does |
| --- | --- |
| click, `↑` / `↓` | Open that pane on the right |
| `Enter` | Open it and move the keyboard focus to it |
| `0`–`9` | Jump to the pane in that window number |
| `Ctrl+n` | New shell (window in your home folder), list stays in front |
| `Delete` | Close the selected plain shell (never a Claude session) |
| `Ctrl+r` | Rename the selected row's window |
| `End` | Close dEck and return your shell |
| `Alt+o` or `Ctrl+Tab` | Flip focus between the list and the right pane |
| `Alt+j` / `Alt+k` | Previous / next row from anywhere; the pane you land on keeps the keyboard |

`Ctrl+Tab` needs your terminal to pass it through. Ghostty, for example, uses it for its own tabs by default, so add `keybind = ctrl+tab=unbind` to its config. `Alt+o` works everywhere.

### Status dots

| Dot | Meaning |
| --- | --- |
| green | working |
| red | idle |
| yellow | waiting for you |
| grey | a plain shell or other program |

Dots for Claude Code sessions come from the `tmux-claude-hatch` tmux plugin if it is installed. Without it, every row gets a grey dot and everything else works the same. To use a different source, point `DECK_AGENT_LIST` at a script that prints the same tab-separated rows.

## How it works

dEck keeps two panes: the list (an `fzf` loop) and a placeholder viewer. Choosing a row runs `tmux swap-pane` to exchange the chosen pane with the viewer; leaving swaps it back. The layout is derived from tmux itself on each refresh, so there is no state file to go stale. Tmux hooks (`window-linked`, `pane-exited` and friends, in `deck.tmux.conf`) trigger a refresh, and rapid key presses are coalesced so holding an arrow key stays smooth.

```
deck            command, dispatches to lib/<name>.sh
deck.tmux.conf  hooks and keys, sourced from ~/.tmux.conf
install.sh      links the command and adds the source-file line
lib/            list, select, swap, restore, heal, rename, close ...
```

## Uninstall

```bash
rm ~/.local/bin/deck
```

Then delete the `# dEck sidebar` and `source-file` lines from `~/.tmux.conf` and reload tmux.

## Troubleshooting

- **Right pane is missing or the list looks stale:** press `F5` in the list. If the layout is broken, `deck close` followed by `deck` rebuilds it.
- **`Ctrl+Tab` does nothing:** your terminal is probably using it. Use `Alt+o`, or unbind it in the terminal as above.
- **Moved the project folder:** run `install.sh` again from the new location, then restart the sidebar.

## License

GNU General Public License v3.0 or later. See [LICENSE](LICENSE). Free to use and change; anything built on it must stay open under the same terms.
