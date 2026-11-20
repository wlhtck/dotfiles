#!/bin/sh
# Dracula custom segment: Claude agents per state across all tmux sessions
tmux list-panes -a -F '#{@claude_state}' | awk '
  $1 == "blocked" { b++ }
  $1 == "working" { w++ }
  $1 == "done"    { d++ }
  $1 == "idle"    { i++ }
  END {
    out = ""
    if (b) out = out " ◆" b
    if (w) out = out " ●" w
    if (d) out = out " ✓" d
    if (i) out = out " ○" i
    print "claude" (out == "" ? " –" : out)
  }'
