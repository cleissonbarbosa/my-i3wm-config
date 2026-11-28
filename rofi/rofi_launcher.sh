#!/usr/bin/env bash
# Application launcher (windows + desktop apps + commands).
#
# Window rows read "<workspace number>  <title>". The app icon already says
# which program it is, so the raw WM_CLASS (com.anthropic.Claude, code, ...)
# only pushed the titles into a ragged second column. {w:2} keeps the number
# and cuts off the icons workspace-names.py appends to the workspace name.
# Typing a class name still finds the window: rofi matches on every field,
# shown or not.
# Extra arguments are handed on to rofi.
rofi -show combi -combi-modes "window,drun,run" -modes combi -show-icons \
  -window-format "{w:2}  {t}" \
  -theme "$HOME/.config/rofi/current-theme.rasi" \
  -display-combi "󰍉 " -display-run "󰆍 " -display-window "󰖯 " -display-drun "󰀻 " \
  "$@"
