# caelestia-todo

Adds a **Todos** tab (opens by default) to the [Caelestia](https://github.com/caelestia-dots/shell) dashboard: a plain-text notepad for one Markdown file. Edits autosave; outside changes (e.g. Syncthing) reload automatically.

The packaged shell in `/etc/xdg/quickshell/caelestia` is never modified. `install.sh` builds a symlink overlay in `~/.config/quickshell/caelestia` with only two patched files, so `caelestia-shell` updates still apply. A pacman hook rebuilds the overlay after each update; if a patch no longer fits, the overlay is removed and the stock shell runs.

## Usage

Set the file in `config.json` (`~` is expanded):

```json
{ "todoFile": "~/notes/goals.md" }
```

```sh
./install.sh     # build overlay, install pacman hook (sudo), restart shell
./uninstall.sh   # remove overlay and hook, restart shell (your file is kept)
```

Re-run `./install.sh` after changing `config.json`. Requires `jq`.
