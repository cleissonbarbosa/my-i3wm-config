#!/usr/bin/env bash
# Feral GameMode hooks (see gamemode/gamemode.ini): quiet desktop while a game
# runs under `gamemoderun`, restored exactly as it was afterwards.
# Usage: gamemode-hook.sh start|end
#
# start  toast, then dunst do-not-disturb; i3bar hidden (a floating game at
#        y=0 no longer has the bar redrawing over it); the
#        wallpaper slideshow paused, so feh never repaints the root window
#        (and with it the whole screen) mid-game
# end    everything back to the state saved at start — a DND you had already
#        switched on yourself stays on
#
# gamemoded runs these from its own systemd user service: DISPLAY and the
# session bus come from its environment, and i3's IPC socket is looked up in
# $XDG_RUNTIME_DIR when I3SOCK is not set.
set -uo pipefail

STATE="${XDG_RUNTIME_DIR:-/tmp}/gamemode-hook.state"

if [[ -z "${I3SOCK:-}" ]]; then
  sock=$(ls -t "${XDG_RUNTIME_DIR:-/run/user/$UID}"/i3/ipc-socket.* 2>/dev/null | head -n 1)
  [[ -n "$sock" ]] && export I3SOCK="$sock"
fi

toast() {
  notify-send -a gamemode -u low -t 2000 -h string:x-dunst-stack-tag:osd "$1" 2>/dev/null || true
}

bar_ids() { i3-msg -t get_bar_config 2>/dev/null | jq -r '.[]' 2>/dev/null; }

slideshow_pid() {
  local pidfile="${XDG_RUNTIME_DIR:-/tmp}/wallpaper-slideshow.pid"
  [[ -r "$pidfile" ]] && cat "$pidfile"
}

case "${1:-}" in
  start)
    dnd=$(dunstctl is-paused 2>/dev/null || echo false)
    {
      echo "dnd=$dnd"
      for id in $(bar_ids); do
        echo "bar=$id:$(i3-msg -t get_bar_config "$id" | jq -r '.mode')"
      done
    } > "$STATE"

    # Announce first: once paused, dunst would queue the toast until the end.
    toast "󰊗 Modo jogo ativado"
    sleep 0.6
    dunstctl set-paused true 2>/dev/null || true

    for id in $(bar_ids); do
      i3-msg "bar mode invisible $id" >/dev/null
    done

    pid=$(slideshow_pid) && kill -STOP "$pid" 2>/dev/null
    ;;

  end)
    dnd=false
    bars=()
    if [[ -r "$STATE" ]]; then
      while IFS='=' read -r key value; do
        case "$key" in
          dnd) dnd=$value ;;
          bar) bars+=("$value") ;;
        esac
      done < "$STATE"
      rm -f "$STATE"
    fi
    # No saved state (e.g. the start hook timed out): fall back to the
    # config's defaults.
    if (( ${#bars[@]} == 0 )); then
      for id in $(bar_ids); do bars+=("$id:dock"); done
    fi

    for entry in "${bars[@]}"; do
      i3-msg "bar mode ${entry#*:} ${entry%%:*}" >/dev/null
    done

    pid=$(slideshow_pid) && kill -CONT "$pid" 2>/dev/null

    if [[ "$dnd" != "true" ]]; then
      dunstctl set-paused false 2>/dev/null || true
      toast "󰊗 Modo jogo desativado"
    fi
    ;;

  *)
    echo "usage: $0 start|end" >&2
    exit 1
    ;;
esac
