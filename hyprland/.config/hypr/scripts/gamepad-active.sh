#!/usr/bin/env bash
# gamepad-active.sh — hypridle condition_cmd for gamepad-aware idle.
#
# hypridle runs this right before on-timeout would fire:
#   exit 0      -> proceed with the idle action (on-timeout)
#   non-zero    -> defer (user is still using a gamepad)
#
# It reads the timestamp maintained by gamepad-watch.sh. This must be FAST
# (hypridle runs condition_cmd synchronously), so it only does a file read and
# an integer comparison — no blocking, no device polling.

set -u

TS="${XDG_CACHE_HOME:-$HOME/.cache}/hypr/gamepad-last-active"
WINDOW="${GAMEPAD_ACTIVE_SECONDS:-60}"

[ -f "$TS" ] || exit 0

last="$(cat "$TS" 2>/dev/null)" || exit 0
case "$last" in
    ''|*[!0-9]*) exit 0 ;; # unset / garbled -> assume idle (fail safe)
esac

now="$(date +%s)"
if [ "$((now - last))" -lt "$WINDOW" ]; then
    exit 1 # active gamepad recently -> defer the idle action
fi

exit 0
