#!/usr/bin/env bash
# i3-resurrect keyed on the workspace number ($mod+F9 save / $mod+F10 restore).
# Usage: workspace-resurrect.sh save|restore
#
# Plain `i3-resurrect save/restore` finds workspaces by *name*, and
# workspace-names.py renames them after the apps they hold: a layout saved as
# "3 󰨞 󰙴" would never be found again from the empty "3 󰅴". --numeric keys the
# files on the number instead. Restore still switches to the name stored in
# the layout file, so the current workspace is renamed to it first — otherwise
# i3 would create a second workspace 3 next to this one.
#
# Restoring onto a workspace that already has windows needs `xdo` (i3-resurrect
# hides and re-maps them with it).
set -uo pipefail

notify() { notify-send -a i3-resurrect -u "${2:-low}" "$1"; }

command -v i3-resurrect >/dev/null 2>&1 || { notify "i3-resurrect não instalado" critical; exit 1; }

dir="$HOME/.i3/i3-resurrect"
read -r num name < <(i3-msg -t get_workspaces | jq -r '.[] | select(.focused) | "\(.num) \(.name)"')

if [[ -z "${num:-}" || "$num" -lt 0 ]]; then
  notify "Workspace sem número, nada a fazer" normal
  exit 1
fi

case "${1:-}" in
  save)
    i3-resurrect save --numeric --workspace "$num" && notify "󰆓 Workspace $num salvo"
    ;;
  restore)
    layout="$dir/workspace_${num}_layout.json"
    if [[ ! -f "$layout" ]]; then
      notify "Nada salvo para a workspace $num" normal
      exit 1
    fi
    saved=$(jq -r '.name // empty' "$layout")
    if [[ -n "$saved" && "$saved" != "$name" ]]; then
      i3-msg "rename workspace to \"${saved//\"/\\\"}\"" >/dev/null
    fi
    i3-resurrect restore --numeric --workspace "$num"
    ;;
  *)
    echo "usage: $0 save|restore" >&2
    exit 1
    ;;
esac
