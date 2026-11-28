#!/usr/bin/env bash
# Pre-renders the blurred lock-screen background so locking is instant
# (i3lock's --blur renders on every lock; this caches the result once).
# Usage: update-lock-bg.sh [image ...]   (default: the current feh wallpapers)
#
# The cache is built at the size of the whole X screen, with each monitor's
# region filled independently. A single 1920x1080 image handed to i3lock's
# --fill on a 3840x1080 screen gets scaled 2x to cover it, so the wallpaper
# ended up blown up and cropped on top of the blur.
set -uo pipefail

cache_dir="$HOME/.cache/i3lock"
out="$cache_dir/bg.png"

# --- source images ----------------------------------------------------------
# feh records one path per monitor in ~/.fehbg, so keep all of them: monitor N
# gets image N, wrapping around when there are fewer images than monitors.
# Only readable files count: theme-switcher.sh calls this with an empty
# LOCK_WALLPAPER when the rice pins no wallpaper of its own, and the .fehbg
# line quotes feh's flags alongside the paths.
images=()
for img in "$@"; do
  [[ -n "$img" && -f "$img" ]] && images+=("$img")
done

# No image given: a rice may pin a lock wallpaper of its own (LOCK_WALLPAPER
# in themes/<name>/colors.sh). The slideshow calls this with no arguments after
# every swap, and must not replace a pinned picture with whatever it drew.
colors="$HOME/.config/rice-theme/colors.sh"
if (( ${#images[@]} == 0 )) && [[ -r "$colors" ]]; then
  # shellcheck disable=SC1090
  pinned=$(. "$colors" 2>/dev/null; printf '%s' "${LOCK_WALLPAPER:-}")
  [[ -n "$pinned" && -f "$pinned" ]] && images+=("$pinned")
fi

if (( ${#images[@]} == 0 )); then
  while IFS= read -r img; do
    [[ -f "$img" ]] && images+=("$img")
  done < <(grep -oP "(?<=')[^']+(?=')" "$HOME/.fehbg" 2>/dev/null)
fi

if (( ${#images[@]} == 0 )); then
  echo "update-lock-bg: no wallpaper found (pass an image path)" >&2
  exit 1
fi

# --- monitor geometry -------------------------------------------------------
# "WIDTHxHEIGHT+X+Y" per output, from xrandr's own numbers rather than an
# assumed resolution. The /NNN physical-size parts are stripped.
mapfile -t monitors < <(
  xrandr --listmonitors 2>/dev/null | awk 'NR>1 {print $3}' | sed 's#/[0-9]*##g'
)

screen=$(xdpyinfo 2>/dev/null | awk '/dimensions:/ {print $2; exit}')

if (( ${#monitors[@]} == 0 )) || [[ -z "$screen" ]]; then
  # No X connection (or xrandr missing): fall back to a single-screen render.
  screen=${screen:-1920x1080}
  monitors=("$screen+0+0")
fi

mkdir -p "$cache_dir"
# Rendered next to the final file and renamed into place, so i3lock never
# opens a half-written image (the slideshow and the theme switcher may both be
# running this at the same moment).
tmp_out="$cache_dir/.bg.$$.png"
trap 'rm -f "$tmp_out"' EXIT

# One convert for the whole screen. Writing a PNG per monitor and compositing
# them one by one spent two thirds of the run encoding and re-reading
# intermediate files (1.9s against 0.6s for two 1080p monitors).
args=(-size "$screen" xc:black)

i=0
for geom in "${monitors[@]}"; do
  size=${geom%%+*}                  # 1920x1080
  offset=+${geom#*+}                # +0+0  /  +1920+0
  img=${images[i % ${#images[@]}]}

  # Blurred at a quarter of the size and scaled back up, which is
  # indistinguishable from a full-size `-blur 0x10`. Then darkened by 30%, so
  # the clock and the ring read on a bright wallpaper too.
  # -gravity is reset after the group: settings made inside the parentheses
  # stay in force outside them, and the offset below counts from the corner.
  args+=(
    \( "$img" -resize "${size}^" -gravity center -extent "$size"
       -scale 25% -blur 0x2.5 -resize 400% -extent "$size"
       -fill black -colorize 30% \)
    -gravity northwest -geometry "$offset" -composite
  )

  i=$((i + 1))
done

# Light compression: a larger file, but this runs after every wallpaper swap
# and zlib at its default level cost more than the rest of the pipeline.
convert "${args[@]}" -define png:compression-level=1 "$tmp_out" || exit 1
mv "$tmp_out" "$out"
echo "Lock background cached: $out (${screen}, ${#monitors[@]} monitor(s))"
