#!/usr/bin/env bash
# Free space of a mount for an i3status-rs custom block.
# Usage: disk-free.sh [--low-only] <mountpoint> <label>
#
# --low-only  print nothing while the disk has room to spare, so the block
#             only takes up bar space once it is worth looking at (Warning or
#             Critical below). The stock disk_space block has no way to hide.
#
# The stock disk_space block cannot express "only while mounted": pointed at
# an unmounted path it turns into a red "failed to retrieve statvfs" pill, and
# if the empty mountpoint directory still exists, statvfs succeeds on the
# parent filesystem and reports the free space of / under the drive's label.
# An empty text makes the block disappear (hide_when_empty in config.toml); it
# still has to be a JSON object, since the block parses every output as JSON.
set -uo pipefail

hidden() { echo '{"text": ""}'; exit 0; }

low_only=false
if [[ "${1:-}" == "--low-only" ]]; then
  low_only=true
  shift
fi

mount=${1:?usage: $0 [--low-only] <mountpoint> <label>}
label=${2:-$(basename "$mount")}

mountpoint -q "$mount" 2>/dev/null || hidden

read -r avail size < <(df -B1 --output=avail,size "$mount" 2>/dev/null | tail -n 1)
[[ -n "${avail:-}" && -n "${size:-}" && "$size" -gt 0 ]] || hidden

# Same thresholds as the stock disk_space block: warning under 20% free,
# critical under 10%.
pct_free=$(( avail * 100 / size ))
state=Idle
(( pct_free < 20 )) && state=Warning
(( pct_free < 10 )) && state=Critical

[[ "$low_only" == true && "$state" == Idle ]] && hidden

# "47GB", C locale so the decimal separator is a dot numfmt/sed agree on.
human=$(LC_ALL=C numfmt --to=si --suffix=B --round=nearest "$avail" | sed 's/\.[0-9]*//')
printf '{"icon":"disk_drive","state":"%s","text":"%s %s"}\n' "$state" "$label" "$human"
