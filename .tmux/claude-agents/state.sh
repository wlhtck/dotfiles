#!/bin/sh
# Claude Code hook: record this pane's agent state for the tmux UI.
# Usage: state.sh working|blocked|done|idle|clear  (hook JSON on stdin is ignored)
cat >/dev/null
[ -n "$TMUX_PANE" ] || exit 0

state=$1
info=$(tmux display-message -p -t "$TMUX_PANE" '#{@claude_state}|#{@claude_name}|#{pane_pid}' 2>/dev/null) || exit 0
current=${info%%|*}
rest=${info#*|}
name=${rest%%|*}

# Agent-team teammates run as `claude --agent-name <name>` directly in the pane
if [ -z "$name" ]; then
  name=$(ps -o command= -p "${rest#*|}" | sed -n 's/.*--agent-name \([^ ]*\).*/\1/p')
  [ -n "$name" ] && tmux set-option -p -t "$TMUX_PANE" @claude_name "$name"
fi

# PreToolUse/PostToolUse fire on every tool call; only redraw on a real change
[ "$state" = "$current" ] && exit 0

if [ "$state" = clear ]; then
  tmux set-option -p -t "$TMUX_PANE" -u @claude_state
else
  tmux set-option -p -t "$TMUX_PANE" @claude_state "$state"
fi

# Ring the pane's bell so tmux flags its window when it needs a look
if [ "$state" = blocked ] || [ "$state" = done ]; then
  tty=$(tmux display-message -p -t "$TMUX_PANE" '#{pane_tty}')
  [ -w "$tty" ] && printf '\a' > "$tty"
fi

for client in $(tmux list-clients -F '#{client_name}'); do
  tmux refresh-client -t "$client"
done
exit 0
