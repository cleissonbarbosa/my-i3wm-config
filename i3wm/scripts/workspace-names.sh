#!/usr/bin/env bash
# Starts workspace-names.py (app icons in the workspace labels) unless it is
# already running — idempotent for the same reason as autotiling.sh: its IPC
# connection survives an in-place `i3 restart`, while exec_always fires on
# every reload.
#
# The daemon needs the i3ipc module: the installer's venv has it (autotiling
# depends on it), and python3-i3ipc provides it system-wide.
set -uo pipefail

script="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/workspace-names.py"

if pgrep -f 'workspace-names\.py( |$)' >/dev/null 2>&1; then
  exit 0
fi

for py in "$HOME/.local/share/my-i3wm-config/venv/bin/python" python3; do
  if "$py" -c 'import i3ipc' >/dev/null 2>&1; then
    exec "$py" "$script"
  fi
done

echo "workspace-names: no python with the i3ipc module (pip install i3ipc)" >&2
exit 1
