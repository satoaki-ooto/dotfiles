#!/bin/zsh
# Layout: main (top-left 60%) + side (top-right 40%) + bottom (full width 30%)
# Bound to prefix+alt+l in ~/.config/herdr/config.toml
set -euo pipefail
# jq -e: pane_id / cwd が取れない（null・欠落）ときは "null" を渡さず失敗させる

# Target the pane the key was pressed in (falls back to the focused pane
# when HERDR_PANE_ID is not set, e.g. when launched as a detached shell command).
pane_json=$(herdr pane current)
pane=$(jq -er '.result.pane.pane_id // empty' <<<"$pane_json")
cwd=$(jq -er '.result.pane.foreground_cwd // .result.pane.cwd // empty' <<<"$pane_json")

herdr pane split "$pane" --direction down  --ratio 0.7 --cwd "$cwd" --no-focus >/dev/null
herdr pane split "$pane" --direction right --ratio 0.6 --cwd "$cwd" --no-focus >/dev/null
