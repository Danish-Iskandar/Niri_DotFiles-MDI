#!/usr/bin/env python3
"""Open the first window on an empty workspace at full width.

niri window rules can't check whether a workspace is empty, so this listens to
niri's event stream. When a new tiled window is the only tiled window on its
workspace, its column is maximized (the same as Mod+F, so Mod+F undoes it).
When a second tiled window then opens there, the first one goes back to its
normal width so both fit. Floating windows are ignored.
Started from niri's config with spawn-at-startup.
"""
import fcntl
import json
import os
import subprocess
import sys

# Only one copy may run, even if started twice.
lock = open(os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "niri-fill-empty-workspace.lock"), "w")
try:
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
except BlockingIOError:
    sys.exit(0)

DRY_RUN = os.environ.get("FILL_DRY_RUN") == "1"


def niri_json(*args):
    out = subprocess.run(["niri", "msg", "--json", *args], capture_output=True, text=True)
    return json.loads(out.stdout) if out.returncode == 0 else None


def action(*args):
    if DRY_RUN:
        print("would run:", *args, flush=True)
    else:
        subprocess.run(["niri", "msg", "action", *args], capture_output=True)


def is_full_width(wid):
    """True if the window currently spans (almost) the whole screen."""
    win = next((w for w in niri_json("windows") or [] if w["id"] == wid), None)
    output = niri_json("focused-output") or {}
    screen_w = (output.get("logical") or {}).get("width") or 0
    tile_w = (((win or {}).get("layout") or {}).get("tile_size") or [0])[0]
    return bool(screen_w) and tile_w >= 0.9 * screen_w


def maximize(wid):
    if is_full_width(wid):      # already maximized, e.g. by the app itself
        return
    action("maximize-column")
    auto_maximized.add(wid)


def unmaximize(old_id, new_id):
    """Give the window maximized earlier its normal width back.

    niri only resizes the focused column, so focus it, toggle maximize off,
    then focus the new window again.
    """
    auto_maximized.discard(old_id)
    if not is_full_width(old_id):   # you already shrank it yourself
        return
    action("focus-window", "--id", str(old_id))
    action("maximize-column")
    action("focus-window", "--id", str(new_id))


windows = {}        # every window niri knows about, by id
known = set()       # windows that existed before, or were already handled
pending = set()     # new windows still waiting for their workspace
auto_maximized = set()  # windows this script maximized

stream = subprocess.Popen(["niri", "msg", "--json", "event-stream"], stdout=subprocess.PIPE, text=True)
for line in stream.stdout:
    try:
        event = json.loads(line)
    except ValueError:
        continue

    if "WindowsChanged" in event:
        windows = {w["id"]: w for w in event["WindowsChanged"]["windows"]}
        known |= set(windows)
        continue
    if "WindowClosed" in event:
        wid = event["WindowClosed"]["id"]
        windows.pop(wid, None)
        known.discard(wid)
        pending.discard(wid)
        auto_maximized.discard(wid)
        continue
    if "WindowOpenedOrChanged" not in event:
        continue

    win = event["WindowOpenedOrChanged"]["window"]
    wid = win["id"]
    windows[wid] = win
    if wid not in known:
        known.add(wid)
        pending.add(wid)
    if wid not in pending or win.get("workspace_id") is None:
        continue
    pending.discard(wid)

    if win.get("is_floating") or not win.get("is_focused"):
        continue
    others = [w for w in windows.values()
              if w["id"] != wid and w.get("workspace_id") == win["workspace_id"] and not w.get("is_floating")]
    if not others:
        maximize(wid)
    elif len(others) == 1 and others[0]["id"] in auto_maximized:
        unmaximize(others[0]["id"], wid)
