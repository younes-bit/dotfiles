#!/usr/bin/env bash
set -euo pipefail

OPTS=(
  --blur 9 --indicator --clock
  --time-str='%H:%M:%S' --date-str='%A, %d %B'
  --radius=118 --ring-width=8
  --inside-color=1e1f29cc --ring-color=bd93f9ff --line-color=00000000
  --keyhl-color=50fa7bff --bshl-color=ff5555ff
  --insidever-color=6272a4ff --ringver-color=8be9fdff
  --insidewrong-color=ff5555ff --ringwrong-color=ff5555ff
  --time-color=f8f8f2ff --date-color=bbbbbbff
)

if [[ -n "${XSS_SLEEP_LOCK_FD:-}" ]]; then
  # i3lock forks only after acquiring the lock. Keep xss-lock's sleep delay
  # until then, and prevent i3lock from inheriting the delay descriptor.
  trap 'pkill -xu "$EUID" i3lock || true' TERM INT
  i3lock "${OPTS[@]}" {XSS_SLEEP_LOCK_FD}<&-
  exec {XSS_SLEEP_LOCK_FD}<&-
  while pgrep -u "$EUID" -x i3lock >/dev/null; do
    sleep 0.5
  done
else
  exec i3lock --nofork "${OPTS[@]}"
fi

