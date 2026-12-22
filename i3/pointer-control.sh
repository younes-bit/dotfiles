#!/usr/bin/env bash
set -euo pipefail

action=${1:-}
kind=${2:-}

case "$action:$kind" in
  toggle:touchpad|toggle:mouse|click-method:touchpad) ;;
  *) printf 'Usage: %s {toggle touchpad|toggle mouse|click-method touchpad}\n' "$0" >&2; exit 2 ;;
esac

# XInput IDs change between sessions, so resolve the physical devices each time.
devices=$(xinput list --short)
ids=$(awk -v kind="$kind" '
  /\[slave[[:space:]]+pointer/ && tolower($0) ~ kind {
    if (match($0, /id=[0-9]+/)) {
      print substr($0, RSTART + 3, RLENGTH - 3)
    }
  }
' <<< "$devices")

if [[ -z "$ids" ]]; then
  notify-send 'Périphérique introuvable' "Aucun $kind détecté par xinput."
  exit 1
fi

if [[ $action == click-method ]]; then
  while IFS= read -r id; do
    xinput set-prop "$id" 'libinput Click Method Enabled' 1 0
  done <<< "$ids"
  exit 0
fi

any_enabled=0
while IFS= read -r id; do
  state=$(xinput list-props "$id" | awk '/Device Enabled \([0-9]+\):/ { print $NF; exit }')
  if [[ $state == 1 ]]; then
    any_enabled=1
  elif [[ $state != 0 ]]; then
    printf 'Cannot read enabled state for XInput device %s\n' "$id" >&2
    exit 1
  fi
done <<< "$ids"

if [[ $any_enabled == 1 ]]; then
  command=disable
  status='désactivé'
else
  command=enable
  status='activé'
fi

while IFS= read -r id; do
  xinput "$command" "$id"
done <<< "$ids"

if [[ $kind == touchpad ]]; then
  label='Pavé tactile'
else
  label='Souris'
fi
notify-send "$label" "$status"
