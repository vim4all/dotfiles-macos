#!/usr/bin/env python3
"""i3status-bt.py's extra blocks for SketchyBar, all set in one call every 2 s
(item `desk`, hidden; also on the desk_update event):

  focus  focus mode is on (Alt+Shift+F, focus-mode.sh) and for how long; ends
         it when the Pomodoro's work phase is over, or after 3 h
  inbox  lines waiting in the Obsidian inbox (Alt+N and tmux prefix i capture there)
  nudge  minutes of keyboard/mouse use without a 5-minute pause and with no
         Pomodoro running, from 30 min; at 50 (then every 20) a notification
  pom    the Pomodoro timer (pom.py) with a bar of the time gone; its colour
         turns as the phase runs out

Each item has a separator `sep.<name>` that shows and hides with it.
The nudge's state lives in ~/.cache/sketchybar-nudge.json between runs.
"""
import json
import os
import re
import subprocess
import time

H = os.path.expanduser
POM_STATE = H("~/.cache/pom/state.json")
FOCUS_STATE = H("~/.cache/focus-mode.json")
FOCUS_MODE = H("~/.config/aerospace/scripts/focus-mode.sh")
NUDGE_FILE = H("~/.cache/sketchybar-nudge.json")
NUDGE_RESET = H("~/.cache/nudge-reset")       # right click on the nudge: "I just had a break"
VAULT = os.environ.get("OBSIDIAN_VAULT") or H("~/Documents/RemoteKnowledgeBase")
INBOX = os.path.join(VAULT, "99_Input", "Inbox.md")

FOCUS_MAX = 3 * 3600
NUDGE_SHOW, NUDGE_AFTER, NUDGE_AGAIN, IDLE_RESET = 30 * 60, 50 * 60, 20 * 60, 5 * 60

TEXT, SUBTEXT0, OVERLAY0 = "0xffcdd6f4", "0xffa6adc8", "0xff6c7086"
MAUVE, PEACH, RED, GREEN, YELLOW, BLUE = ("0xffcba6f7", "0xfffab387", "0xfff38ba8",
                                          "0xffa6e3a1", "0xfff9e2af", "0xff89b4fa")


def read_json(path):
    try:
        with open(path) as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def write_json(path, value):
    tmp = f"{path}.{os.getpid()}"
    with open(tmp, "w") as f:
        json.dump(value, f)
    os.replace(tmp, path)


def pom_state():
    st = read_json(POM_STATE)
    try:
        os.kill(int(st["pid"]), 0)
        return st
    except (OSError, ValueError, KeyError, TypeError):
        return None


def idle_seconds():
    out = subprocess.run(["ioreg", "-c", "IOHIDSystem", "-d", "4"], capture_output=True, text=True).stdout
    m = re.search(r'"HIDIdleTime" = (\d+)', out)
    return int(m.group(1)) / 1e9 if m else 0.0


def show(name, label=None, icon=None, color=TEXT):
    if label is None:
        return ["--set", name, "drawing=off", "--set", f"sep.{name}", "drawing=off"]
    return ["--set", name, "drawing=on", f"label={label}", f"icon={icon}",
            f"icon.color={color}", f"label.color={color}", "--set", f"sep.{name}", "drawing=on"]


def focus(pom, now):
    st = read_json(FOCUS_STATE)
    if not st:
        return show("focus")
    phase = pom.get("phase") if pom else None
    reason = None
    if phase == "work" and not st.get("seen_work"):
        st["seen_work"] = True                         # its Pomodoro is running
        write_json(FOCUS_STATE, st)
    elif st.get("seen_work") and phase != "work":
        reason = "Pomodoro done: break time"
    if now - st.get("since", now) > FOCUS_MAX:
        reason = "On for 3 hours"
    if reason:
        subprocess.run([FOCUS_MODE, "off", reason], timeout=20)
        return show("focus")
    return show("focus", f"focus {int((now - st.get('since', now)) // 60)}m", "󰂛", MAUVE)


def inbox():
    try:
        with open(INBOX, encoding="utf-8", errors="replace") as f:
            n = sum(1 for line in f if line.startswith("- "))
    except OSError:
        n = 0
    if not n:
        return show("inbox")
    return show("inbox", str(n), "󰚇", SUBTEXT0 if n <= 5 else YELLOW if n <= 15 else PEACH)


def nudge(pom, now):
    st = read_json(NUDGE_FILE) or {}
    since, nudged = st.get("active_since"), st.get("nudged_at")
    idle = idle_seconds()
    if os.path.exists(NUDGE_RESET):
        os.remove(NUDGE_RESET)
        since, nudged = now, None
    item = show("nudge")
    if idle >= IDLE_RESET:
        since = nudged = None                          # away or locked: that was a break
    elif pom and pom.get("phase") in ("work", "short", "long", "wait"):
        since, nudged = now, None                      # the Pomodoro takes care of breaks
    else:
        if since is None:
            since = now - idle
        streak = now - since
        if streak >= NUDGE_AFTER and (nudged is None or now - nudged >= NUDGE_AGAIN):
            nudged = now
            subprocess.run(["osascript", "-e", "on run argv", "-e",
                            "display notification (item 2 of argv) with title (item 1 of argv)",
                            "-e", "end run", f"{int(streak // 60)} min without a break",
                            "Stand up, water, look out of the window: 5 minutes. "
                            "Click the timer in the bar to start a Pomodoro."])
        if streak >= NUDGE_SHOW:
            color = SUBTEXT0 if streak < NUDGE_AFTER else PEACH if streak < 90 * 60 else RED
            item = show("nudge", f"{int(streak // 60)}m", "󰥔", color)
    write_json(NUDGE_FILE, {"active_since": since, "nudged_at": nudged})
    return item


def pom_item(st, now):
    if not st or st.get("phase") not in ("work", "short", "long", "wait"):
        return show("pom")
    phase = st["phase"]
    if phase == "wait":
        return show("pom", "work?" if st.get("next") == "work" else "break?", "󰐊", YELLOW)
    rem = st.get("remaining", 0) if st.get("paused") else max(0, st.get("ends_at", 0) - now)
    m, s = divmod(int(-(-rem // 1)), 60)
    total = st.get("total") or 0
    left = rem / total if total > 0 else 1.0
    gone = min(6, max(0, round((1 - left) * 6)))
    label = f"{m:02d}:{s:02d} " + "▰" * gone + "▱" * (6 - gone)
    if st.get("paused"):
        return show("pom", label, "󰏤", OVERLAY0)
    if phase == "work":
        return show("pom", label, "󰔟", GREEN if left > 0.5 else YELLOW if left > 0.2 else RED)
    return show("pom", label, "󰅶", PEACH if left <= 0.2 else BLUE if phase == "long" else GREEN)


def main():
    now = time.time()
    pom = pom_state()
    args = focus(pom, now) + inbox() + nudge(pom, now) + pom_item(pom, now)
    subprocess.run(["sketchybar", *args])


if __name__ == "__main__":
    main()
