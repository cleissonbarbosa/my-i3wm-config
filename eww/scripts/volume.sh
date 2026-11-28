#!/usr/bin/env bash
# Current sink volume as an integer percentage (for the eww slider).
# Usage: volume.sh            print it once
#        volume.sh --follow   print it, then again on every sink/default-sink
#                             change (a deflisten in eww.yuck: the slider
#                             follows the volume keys instantly, no polling)
# LC_ALL=C: mawk parses numbers via locale-aware strtod (pt_BR uses comma)
set -uo pipefail

current() {
  LC_ALL=C wpctl get-volume @DEFAULT_AUDIO_SINK@ |
    LC_ALL=C awk '{gsub(",", ".", $2); printf "%d\n", $2 * 100 + 0.5}'
}

current
[[ "${1:-}" == "--follow" ]] || exit 0

# stdbuf: pactl would block-buffer its events into the pipe. LC_ALL=C: the
# event lines are translated otherwise. "on sink #" deliberately excludes
# "on sink-input #" (per-app streams), which fire far more often.
LC_ALL=C stdbuf -oL pactl subscribe 2>/dev/null | while read -r event; do
  case "$event" in
    *"on sink #"* | *"on server"*) current ;;
  esac
done
