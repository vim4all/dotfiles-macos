#!/bin/bash
# Alt+Backspace: open Notification Centre, which macOS shows when the clock in
# the menu bar is clicked. Needs the Accessibility permission (AeroSpace has it).
osascript <<'AS'
tell application "System Events" to tell process "ControlCenter"
  click (first menu bar item of menu bar 1 whose value of attribute "AXIdentifier" is "com.apple.menuextra.clock")
end tell
AS
