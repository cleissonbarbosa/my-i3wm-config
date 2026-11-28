#!/usr/bin/env bash
# Screen-sharing indicator for a persistent i3status-rs custom block: shows
# which site is sharing the screen (e.g. meet.google.com) and an empty text
# (hidden through hide_when_empty) otherwise.
#
# The privacy block cannot see this on X11: Chromium-based browsers (Brave,
# Chrome) grab the screen straight from the X server (XShm) there, and only
# go through PipeWire on Wayland. What they do show is their own
# "<site> is sharing your screen." bar — a small top-level window owned by the
# browser, with no WM_CLASS and a translated title
# ("O meet.google.com está compartilhando sua tela."). This follows i3's
# window events and reports that window while it exists; no polling.
set -uo pipefail

# Titles of the sharing bar, English and pt_BR ("sua tela" / "uma janela").
# Only windows without a WM_CLASS are considered: a browser tab whose title
# happens to read "... is sharing ..." lives in a classed browser window.
PATTERN='^(?:O |A )?(?<site>\S+) (?:está compartilhando|is sharing) '

last=""

emit() {
  local sites
  sites=$(i3-msg -t get_tree 2>/dev/null | jq -r --arg re "$PATTERN" '
    [ .. | objects
      | select(.window? != null and (.window_properties.class? // null) == null)
      | (.name // "") | capture($re)? | .site ]
    | unique | join(", ")' 2>/dev/null)

  if [[ -n "$sites" ]]; then
    # "xrandr" is the icon the privacy block uses for screen capture too.
    last=$(jq -cn --arg text "$sites" '{icon: "xrandr", state: "Warning", text: $text}')
  else
    last='{"text": ""}'
  fi
  printf '%s\n' "$last" 2>/dev/null
}

# i3status-rs does not kill a persistent block's command when it restarts in
# place, and i3bar being respawned by an i3 restart orphans it the same way:
# the current state is re-sent every HEARTBEAT seconds so that, once nobody
# reads the pipe any more, the write raises SIGPIPE, which ends this copy and
# (EXIT trap) its i3-msg.
HEARTBEAT=${SHARE_HEARTBEAT:-60}
sub_pid=""
trap 'exit 0' PIPE
trap '[[ -n "$sub_pid" ]] && kill "$sub_pid" 2>/dev/null' EXIT

# The subscription ends when i3 restarts; pick it back up.
# stdbuf: writing into a pipe, i3-msg would block-buffer its events.
while true; do
  emit
  exec 3< <(exec stdbuf -oL i3-msg -t subscribe -m '["window"]' 2>/dev/null)
  sub_pid=$!
  while true; do
    if read -r -t "$HEARTBEAT" event <&3; then
      # The bar appears (new), goes away (close) or switches between
      # "screen" and "window" (title); focus changes and the like are noise.
      case "$event" in
        *'"change":"new"'* | *'"change":"close"'* | *'"change":"title"'*) emit ;;
      esac
    elif (( $? > 128 )); then
      printf '%s\n' "$last" 2>/dev/null
    else
      break  # EOF: i3 went away (restart)
    fi
  done
  exec 3<&-
  kill "$sub_pid" 2>/dev/null
  sleep 2
done
