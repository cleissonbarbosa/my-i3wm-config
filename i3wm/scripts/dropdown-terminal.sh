#!/usr/bin/env bash
# Quake-style dropdown terminal on the i3 scratchpad: a dedicated WezTerm,
# toggled through the generic scratch.sh (see there, and the matching
# for_window rule in the i3 config).
exec "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/scratch.sh" \
  dropdown-terminal wezterm start --class dropdown-terminal
