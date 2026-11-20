#!/bin/sh
# Jump to the next Claude pane waiting on input, cycling across all sessions
current=$(tmux display-message -p '#{pane_id}')
targets=$(tmux list-panes -a -F '#{pane_id} #{@claude_state}' | awk '$2 == "blocked" { print $1 }')

if [ -z "$targets" ]; then
  tmux display-message 'No Claude agents waiting on you'
  exit 0
fi

next=$(printf '%s\n' "$targets" | awk -v cur="$current" '
  NR == 1 { first = $1 }
  found && !picked { print; picked = 1 }
  $1 == cur { found = 1 }
  END { if (!picked) print first }')

tmux switch-client -t "$next" \; select-window -t "$next" \; select-pane -t "$next"
