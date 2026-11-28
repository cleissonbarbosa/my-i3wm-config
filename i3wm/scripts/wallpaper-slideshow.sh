#!/usr/bin/env bash
# Random wallpaper slideshow using feh.
# Override via environment: WALLPAPER_DIR, WALLPAPER_INTERVAL (seconds).
#
# Per-theme wallpapers: when "$WALLPAPER_DIR/<active theme>/" exists (e.g.
# ".../desktop background/nord/"), only that folder is used, so switching the
# rice also switches the mood of the wallpapers. Without it every image under
# WALLPAPER_DIR is fair game, sub-folders included. The folder may contain
# symlinks instead of copies (ln -s ../picture.png nord/).
#
# Send SIGUSR1 to skip to the next wallpaper immediately ($mod+F5):
#   pkill -USR1 -f '[w]allpaper-slideshow.sh'
# The bracket stops the pattern from matching the shell that runs pkill.

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Pictures/desktop background}"
# 20 minutes. A swap is a hard cut (feh cannot cross-fade) that repaints both
# monitors and makes picom redo every blurred surface, so at the old 30s it
# was a constant flicker in the corner of the eye rather than a change of
# scenery. $mod+F5 skips ahead whenever you want a new one sooner.
WALLPAPER_INTERVAL="${WALLPAPER_INTERVAL:-1200}"

if [[ ! -d "$WALLPAPER_DIR" ]]; then
  echo "wallpaper-slideshow: directory not found: $WALLPAPER_DIR" >&2
  exit 1
fi

# Guard against duplicate instances (e.g. accidental double exec)
pidfile="${XDG_RUNTIME_DIR:-/tmp}/wallpaper-slideshow.pid"
if [[ -f "$pidfile" ]] && kill -0 "$(cat "$pidfile")" 2>/dev/null; then
  exit 0
fi
echo $$ > "$pidfile"
# The timer goes down with the script: left alone, the backgrounded sleep
# below would outlive it by up to a whole interval.
timer_pid=""
trap 'rm -f "$pidfile"; [[ -n "$timer_pid" ]] && kill "$timer_pid" 2>/dev/null' EXIT

# SIGUSR1 only has to interrupt the wait below; the loop then rolls a new
# wallpaper on its own.
trap ':' USR1

theme_file="$HOME/.config/rice-theme/current"
script_dir=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
lock_bg_pid=""

# find instead of a glob: it survives sub-directories and non-image files,
# and the glob would have been passed to feh verbatim on an empty match.
# -L plus realpath: a theme folder can hold symlinks into the main collection,
# so one picture suits several rices without being copied. Resolving them
# keeps a linked picture from being listed (and so drawn) more than once when
# the whole collection is in play.
list_images() {
  find -L "$1" -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
    -exec realpath -- {} + | sort -u
}

while true; do
  # Re-read every round: theme-switcher.sh sends SIGUSR1 right after a switch.
  wallpapers=()
  theme=$(cat "$theme_file" 2>/dev/null || true)
  if [[ -n "$theme" && -d "$WALLPAPER_DIR/$theme" ]]; then
    mapfile -t wallpapers < <(list_images "$WALLPAPER_DIR/$theme")
  fi
  # No theme folder, or an empty one: use the whole collection.
  if (( ${#wallpapers[@]} == 0 )); then
    mapfile -t wallpapers < <(list_images "$WALLPAPER_DIR")
  fi

  if (( ${#wallpapers[@]} == 0 )); then
    echo "wallpaper-slideshow: no images found in $WALLPAPER_DIR" >&2
    exit 1
  fi

  feh --randomize --bg-fill "${wallpapers[@]}"

  # Keep the lock screen's blurred background in step with what is on screen:
  # it used to be rebuilt only on a theme switch, so locking showed whichever
  # wallpaper was up back then. Niced and in the background (about a second
  # of ImageMagick per swap); a run still going from the previous swap is
  # dropped so an older picture cannot land after a newer one.
  [[ -n "$lock_bg_pid" ]] && kill "$lock_bg_pid" 2>/dev/null
  nice -n 19 "$script_dir/update-lock-bg.sh" >/dev/null 2>&1 &
  lock_bg_pid=$!

  # A backgrounded sleep + `wait` returns as soon as SIGUSR1 arrives;
  # a plain `sleep` would only be interrupted after the trap ran.
  sleep "$WALLPAPER_INTERVAL" &
  timer_pid=$!
  wait "$timer_pid" 2>/dev/null
  # Woken early by SIGUSR1, the timer is still counting: stop it, or every
  # skipped wallpaper leaves a sleep behind for the rest of the interval.
  kill "$timer_pid" 2>/dev/null
done
