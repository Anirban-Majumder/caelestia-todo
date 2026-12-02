#!/usr/bin/env bash
# Removes the overlay and pacman hook; the stock Caelestia shell runs again.
# Your todo file is left untouched.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
rm -rf "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/caelestia"
sudo rm -f /etc/pacman.d/hooks/caelestia-todo.hook
echo "caelestia-todo: removed"
"$HERE/restart-shell.sh"
