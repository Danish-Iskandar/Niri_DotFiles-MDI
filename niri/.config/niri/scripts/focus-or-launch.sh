#!/bin/sh
# Jump to an app's window if it's open, otherwise start the app.
#   focus-or-launch.sh <app-id pattern> <command to start it...>
# The pattern is a case-insensitive regex matched against niri's app-id
# (see "niri msg windows"). With several matching windows, the one you
# used most recently wins.

pattern=$1
shift

id=$(niri msg --json windows | jq -r --arg p "$pattern" '
    [.[] | select(.app_id != null and (.app_id | test($p; "i")))]
    | max_by((.focus_timestamp.secs // 0) * 1000000000 + (.focus_timestamp.nanos // 0))
    | .id // empty')

if [ -n "$id" ]; then
    exec niri msg action focus-window --id "$id"
else
    exec "$@"
fi
