#!/bin/sh
# Toggle whether closing the laptop lid suspends the system.
#   lid-awake-toggle.sh          flip it on/off
#   lid-awake-toggle.sh status   print "on" or "off"
# "On" means a systemd-inhibit lock on handle-lid-switch is held, so logind
# ignores the lid. It needs no root and ends at logout/reboot (safe default).
# Idle suspend and the Sleep button still work.

match='systemd-inhibit --what=handle-lid-switch --who=niri-lid-awake'

running() { pgrep -f "$match" >/dev/null; }

case $1 in
    status)
        if running; then echo on; else echo off; fi
        exit 0 ;;
esac

if running; then
    pkill -f "$match"
    notify-send -a "Lid" -i system-suspend "Lid close will sleep again" 2>/dev/null
else
    setsid -f systemd-inhibit --what=handle-lid-switch --who=niri-lid-awake \
        --why="Keep awake on lid close" --mode=block sleep infinity >/dev/null 2>&1
    notify-send -a "Lid" -i caffeine-cup-full "Lid close: staying awake" \
        "Closing the lid won't suspend until you toggle this off." 2>/dev/null
fi
