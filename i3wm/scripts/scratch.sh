#!/usr/bin/env bash
# Quake-style scratchpad toggle for any program.
# Usage: scratch.sh <class> <command...>
#
# The first call runs <command>, which must give its window the WM_CLASS class
# <class> (wezterm: `start --class <class>`); a for_window rule in the i3
# config floats it, sizes it and parks it on the scratchpad. Every later call
# toggles that window on the focused monitor. picom drops it in from the top
# edge (see the dropdown/scratch rule in picom.conf).
set -uo pipefail

class=${1:?usage: $0 <class> <command...>}
shift
(( $# )) || { echo "usage: $0 <class> <command...>" >&2; exit 1; }

if i3-msg -t get_tree | jq -e --arg class "$class" \
    '.. | select(.window_properties?.class? == $class)' >/dev/null 2>&1; then
  i3-msg "[class=\"^${class}\$\"] scratchpad show" >/dev/null
else
  exec "$@"
fi
