#!/usr/bin/env bash
# Now-playing state for the eww dashboard (a deflisten in eww.yuck): one JSON
# line per change, {"status", "text", "art"}. `playerctl --follow` blocks
# until the player changes something, so nothing polls in the meantime.
#
# Album art: browsers hand out file:// URLs to temporary files that vanish when
# the tab moves on, Spotify hands out https:// ones. Both are copied into
# ~/.cache/eww under a hashed name, which also keeps odd characters out of the
# CSS url() the widget builds from the path.
set -uo pipefail

CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/eww"
mkdir -p "$CACHE"
# Keep the cache from growing forever.
find "$CACHE" -maxdepth 1 -name 'art-*' -mtime +7 -delete 2>/dev/null

art_for() {  # art_for <mpris:artUrl> -> local path or nothing
  local url=$1 path src
  [[ -n "$url" ]] || return 0
  path="$CACHE/art-$(printf '%s' "$url" | md5sum | cut -c1-16)"
  if [[ ! -s "$path" ]]; then
    case "$url" in
      file://*)
        src=${url#file://}
        src=$(printf '%b' "${src//%/\\x}")  # percent-decoding
        cp -f "$src" "$path" 2>/dev/null || return 0
        ;;
      http://* | https://*)
        curl -fsSL --max-time 5 -o "$path" "$url" 2>/dev/null || { rm -f "$path"; return 0; }
        ;;
      *) return 0 ;;
    esac
  fi
  printf '%s' "$path"
}

emit() {  # emit <status> <artist> <title> <artUrl>
  local status=${1:-Stopped} text
  if [[ -n "${2:-}" && -n "${3:-}" ]]; then
    text="$2 — $3"
  else
    text="${3:-$2}"
  fi
  [[ -z "$text" ]] && status=Stopped
  jq -cn --arg status "$status" --arg text "$text" --arg art "$(art_for "${4:-}")" \
    '{status: $status, text: $text, art: $art}'
}

emit Stopped "" "" ""

# The unit separator never shows up in a title, unlike a tab or a dash.
sep=$'\x1f'
playerctl --follow metadata \
  --format "{{status}}${sep}{{artist}}${sep}{{title}}${sep}{{mpris:artUrl}}" 2>/dev/null |
  while IFS="$sep" read -r status artist title art; do
    emit "$status" "$artist" "$title" "$art"
  done
