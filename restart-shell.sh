#!/usr/bin/env bash
# Restarts the Caelestia shell through Hyprland so it outlives this terminal.
caelestia shell -k >/dev/null 2>&1 || true
for _ in $(seq 20); do pgrep -f '^qs -c caelestia' >/dev/null || break; sleep 0.25; done
pkill -f '^qs -c caelestia' 2>/dev/null; sleep 0.5
if hyprctl dispatch 'hl.dsp.exec_cmd("caelestia shell -d")' >/dev/null 2>&1 ||
   hyprctl dispatch exec "caelestia shell -d" >/dev/null 2>&1; then
  echo "caelestia-todo: shell restarted"
else
  echo "caelestia-todo: restart the shell yourself (Ctrl+Super+Alt+R)" >&2
fi
