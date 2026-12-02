#!/usr/bin/env bash
# Adds a "Todos" tab (first tab) to the Caelestia dashboard without touching
# the packaged shell. Builds a symlink overlay in ~/.config/quickshell/caelestia
# so caelestia-shell updates still apply. Re-run after editing config.json.
#   ./install.sh            build overlay, install pacman hook, restart shell
#   ./install.sh --no-hook  build overlay only (used by the pacman hook)
set -euo pipefail
SRC=/etc/xdg/quickshell/caelestia
HERE=$(cd "$(dirname "$0")" && pwd)
DST=${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/caelestia
HOOK=/etc/pacman.d/hooks/caelestia-todo.hook

[[ -f $SRC/shell.qml ]] || { echo "Caelestia shell not found at $SRC" >&2; exit 1; }

TODO_FILE=$(jq -r '.todoFile' "$HERE/config.json")
[[ -n $TODO_FILE && $TODO_FILE != null ]] || { echo "config.json: todoFile missing" >&2; exit 1; }
TODO_FILE=${TODO_FILE/#\~/$HOME}
mkdir -p "$(dirname "$TODO_FILE")"; touch "$TODO_FILE"

rm -rf "$DST"
mkdir -p "$DST/modules/dashboard" "$DST/modules/drawers"
link_except() { # dir, excluded names...
  local d=$1; shift
  for f in "$SRC/$d"/*; do
    local n; n=$(basename "$f")
    [[ " $* " == *" $n "* ]] || ln -s "$f" "$DST/$d/$n"
  done
}
link_except "" modules
link_except modules dashboard drawers
link_except modules/dashboard Content.qml
link_except modules/drawers ContentWindow.qml

fail() { echo "caelestia-todo: $1 — removing overlay, stock shell will run" >&2; rm -rf "$DST"; exit 1; }

C=$DST/modules/dashboard/Content.qml
cp "$SRC/modules/dashboard/Content.qml" "$C"
grep -q 'const allTabs = \[' "$C" || fail "Content.qml tab anchor missing"
grep -q 'WeatherTab {}' "$C" || fail "Content.qml component anchor missing"
perl -0pi -e 's/(const allTabs = \[\n)/$1            {\n                component: todoComponent,\n                iconName: "checklist",\n                text: "Todos",\n                enabled: true\n            },\n/' "$C"
perl -0pi -e 's/(WeatherTab \{\}\n\s*\})/$1\n\n            Component {\n                id: todoComponent\n\n                TodoTab {}\n            }/' "$C"

W=$DST/modules/drawers/ContentWindow.qml
cp "$SRC/modules/drawers/ContentWindow.qml" "$W"
grep -q 'screenState.launcher || screenState.session ?' "$W" || fail "ContentWindow.qml focus anchor missing"
sed -i 's/screenState.launcher || screenState.session ?/screenState.launcher || screenState.session || screenState.dashboard ?/' "$W"

sed "s|@TODO_FILE@|$TODO_FILE|" "$HERE/TodoTab.qml.in" > "$DST/modules/dashboard/TodoTab.qml"
echo "caelestia-todo: overlay built at $DST (file: $TODO_FILE)"

[[ ${1:-} == --no-hook ]] && exit 0

sudo install -Dm644 /dev/stdin "$HOOK" <<HOOKEOF
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = caelestia-shell

[Action]
Description = Rebuilding caelestia-todo overlay...
When = PostTransaction
Exec = /usr/bin/runuser -u $USER -- $HERE/install.sh --no-hook
HOOKEOF
echo "caelestia-todo: pacman hook installed at $HOOK"

"$HERE/restart-shell.sh"
