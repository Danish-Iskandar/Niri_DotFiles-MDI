#!/bin/sh
# Windows Win+P style display switcher for niri.
#   display-mode.sh                 pick from a fuzzel menu
#   display-mode.sh laptop|monitor|both
# The output to keep is turned on before the other is turned off, so the
# screen never goes fully black. Positions come from config.kdl. A config
# reload or niri restart turns both outputs back on.

laptop=eDP-1
monitor=HDMI-A-1
dir=$(dirname "$0")

mode=$1
if [ -z "$mode" ]; then
    lid=$("$dir/lid-awake-toggle.sh" status | tr a-z A-Z)
    choice=$(printf '%s\n' \
        "Laptop only" \
        "Monitor only" \
        "Extend (both)" \
        "Lid close: keep awake [$lid]" |
        fuzzel --dmenu --prompt "Display: " --lines 4) || exit 0
    case $choice in
        "Laptop only")   mode=laptop ;;
        "Monitor only")  mode=monitor ;;
        "Extend (both)") mode=both ;;
        "Lid close"*)    exec "$dir/lid-awake-toggle.sh" ;;
        *) exit 0 ;;
    esac
fi

case $mode in
    laptop)
        niri msg output "$laptop" on
        niri msg output "$monitor" off ;;
    monitor)
        niri msg output "$monitor" on
        niri msg output "$laptop" off ;;
    both)
        niri msg output "$laptop" on
        niri msg output "$monitor" on ;;
    *)
        echo "usage: $0 [laptop|monitor|both]" >&2
        exit 1 ;;
esac
