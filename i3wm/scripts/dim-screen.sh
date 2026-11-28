#!/usr/bin/env bash
# xss-lock notifier: fades both monitors down during the last seconds before
# the automatic lock, so going idle gives a visible warning instead of an
# abrupt lock. Any key or mouse movement cancels it.
#
# Wiring (i3 config): `xset s 590 10` fires the X screen saver at 590s, which
# makes xss-lock run this script; 10s later (one saver cycle) it starts the
# locker. xss-lock ends the script with SIGHUP on user activity and SIGTERM
# when the locker starts; both restore the original brightness at once.
#
# `xset s noblank` + `xset s noexpose` keep the X server from painting its own
# black saver window when the saver activates, which would otherwise hide the
# fade entirely.
#
# Dimming goes through xrandr's software gamma on every output, relative to
# each output's current factor, so it composes with brightness-osd.sh's
# xrandr backend and does nothing to a real backlight.
set -uo pipefail

FADE_SECONDS=${DIM_FADE_SECONDS:-8}
TARGET=${DIM_TARGET:-0.25}   # fraction of the current brightness to end at
STEPS=24

# --- Games: stay out of the way ----------------------------------------------
# A game played with a controller sends no X input, so X counts the player as
# idle: without this the screen dimmed, and then locked, mid-game. While a
# game is up, restart X's idle clock instead (`xset s reset`, which postpones
# DPMS as well) and quit: xss-lock sees the saver go off and never starts the
# locker. This runs once per saver activation, i.e. every ~10 idle minutes.
#
# Games only, on purpose — not "any fullscreen window": a fullscreen terminal
# left behind must still lock. Browsers and video players suspend the X screen
# saver on their own while they play.
# Same classes as the game rules in the i3 config and picom.conf; extend both.
GAME_CLASSES='^(steam_app_[0-9]+|gamescope)$'

game_running() {
  gamemoded -s 2>/dev/null | grep -q 'is active' && return 0

  local visible
  visible=$(i3-msg -t get_workspaces 2>/dev/null | jq -c '[.[] | select(.visible) | .name]') \
    || return 1
  # Only workspaces shown on a monitor: a game parked on a hidden workspace or
  # in the scratchpad does not keep the session awake.
  i3-msg -t get_tree 2>/dev/null | jq -e --argjson visible "$visible" --arg games "$GAME_CLASSES" '
    [ .. | objects
      | select(.type? == "workspace" and (.name as $n | any($visible[]; . == $n)))
      | .. | objects
      | select((.window_properties.class? // "") | test($games)) ]
    | length > 0' >/dev/null 2>&1
}

if game_running; then
  xset s reset
  exit 0
fi

declare -A original=()
while read -r output factor; do
  [[ -n "$output" && -n "$factor" ]] && original[$output]=$factor
done < <(xrandr --verbose 2>/dev/null | awk '/ connected/ {o = $1} /Brightness:/ {print o, $2}')

(( ${#original[@]} )) || exit 0

set_all() {  # set_all <fraction of the original brightness>
  local output value
  for output in "${!original[@]}"; do
    value=$(LC_ALL=C awk -v b="${original[$output]}" -v f="$1" 'BEGIN { printf "%.3f", b * f }')
    xrandr --output "$output" --brightness "$value" 2>/dev/null
  done
}

restore() {
  local output
  for output in "${!original[@]}"; do
    xrandr --output "$output" --brightness "${original[$output]}" 2>/dev/null
  done
}

sleeper=""
finish() {
  [[ -n "$sleeper" ]] && kill "$sleeper" 2>/dev/null
  restore
  exit 0
}
trap finish HUP TERM INT

step_time=$(LC_ALL=C awk -v t="$FADE_SECONDS" -v n="$STEPS" 'BEGIN { printf "%.3f", t / n }')

# Ease-out: most of the drop happens early, so the warning is noticeable
# right away and the screen is still readable when the locker takes over.
for (( i = 1; i <= STEPS; i++ )); do
  fraction=$(LC_ALL=C awk -v i="$i" -v n="$STEPS" -v t="$TARGET" \
    'BEGIN { p = i / n; e = 1 - (1 - p) ^ 3; printf "%.4f", 1 - (1 - t) * e }')
  set_all "$fraction"
  # Background sleep + wait: the traps run as soon as a signal arrives
  # instead of after the current sleep finishes.
  sleep "$step_time" & sleeper=$!
  wait "$sleeper"
done

sleep infinity & sleeper=$!
wait "$sleeper"
