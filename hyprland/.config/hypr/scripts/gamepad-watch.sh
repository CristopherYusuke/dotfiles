#!/usr/bin/env bash
# gamepad-watch.sh — record the last time any joystick/gamepad produced input.
#
# Why this exists: Wayland compositors (Hyprland) and therefore hypridle
# (via ext-idle-notify-v1) only count keyboard / pointer / touch / tablet
# activity as "user activity". Joystick/gamepad axes and buttons never reset
# the idle timer, so hypridle fires mid-game.
#
# This watcher reads joystick devices WITHOUT grabbing them (the game keeps
# receiving every event) and writes a timestamp that hypridle's condition_cmd
# (gamepad-active.sh) checks.

set -u

TS="${XDG_CACHE_HOME:-$HOME/.cache}/hypr/gamepad-last-active"
WAKE_TS="${TS}.wake"
mkdir -p "$(dirname "$TS")"
touch "$TS"

mark_active() {
    date +%s > "$TS"

    # Optional: wake the displays when gamepad input arrives after DPMS off.
    # "dpms on" is a cheap no-op when the screens are already on; it is
    # throttled across all readers to once every 5s. Delete this block if you
    # do not want the gamepad to wake the screen.
    local now last
    now="$(date +%s)"
    last="$(cat "$WAKE_TS" 2>/dev/null || echo 0)"
    if [ "$((now - last))" -ge 5 ]; then
        echo "$now" > "$WAKE_TS"
        hyprctl dispatch 'hl.dsp.dpms({action = "on"})' >/dev/null 2>&1 || true
    fi
}

reader_evdev() { # $1 = /dev/input/eventX
    # stdbuf -oL forces line buffering so each event is seen immediately.
    # Only lines starting with "Event:" are real input; evtest also prints a
    # big capability header at startup that we must ignore.
    stdbuf -oL evtest "$1" 2>/dev/null | while read -r line; do
        case "$line" in
            Event:*) mark_active ;;
        esac
    done
}

reader_js() { # $1 = /dev/input/jsX (legacy joystick interface, no evdev node)
    while [ -e "$1" ]; do
        # js_event is 8 bytes; any bytes read = activity.
        if timeout 1 dd bs=8 count=1 < "$1" 2>/dev/null | grep -q .; then
            mark_active
        else
            sleep 0.2
        fi
    done
}

list_evdev() {
    for d in /dev/input/event*; do
        [ -e "$d" ] || continue
        udevadm info --query=property --name="$d" 2>/dev/null | grep -q '^ID_INPUT_JOYSTICK=1$' && echo "$d"
    done
}

list_js() {
    for d in /dev/input/js*; do [ -e "$d" ] && echo "$d"; done
}

declare -A PIDS

while true; do
    # Reap readers whose device has disappeared.
    for d in "${!PIDS[@]}"; do
        if ! kill -0 "${PIDS[$d]}" 2>/dev/null; then
            wait "${PIDS[$d]}" 2>/dev/null
            unset 'PIDS[$d]'
        fi
    done

    # (Re)start a reader for any joystick device we aren't watching yet.
    for d in $(list_evdev); do
        [ -n "${PIDS[$d]+x}" ] && continue
        reader_evdev "$d" &
        PIDS[$d]=$!
    done
    for d in $(list_js); do
        [ -n "${PIDS[$d]+x}" ] && continue
        reader_js "$d" &
        PIDS[$d]=$!
    done

    sleep 5
done
