#!/bin/bash
# Only for a cloud Mac with an English system: picks the saver in System Settings, opens its options again and again, runs it, prints what it did.
cd "$(dirname "$0")"; clang -fobjc-arc ax.m -o /tmp/ax -framework Cocoa || exit 1
shot() { screencapture -x /tmp/s.png; sips -Z 1000 -s format jpeg -s formatOptions 45 /tmp/s.png --out /tmp/s.jpg >/dev/null; echo "SHOT $1"; base64 -i /tmp/s.jpg | fold -w 4000; echo ENDSHOT; }
bash ../mac/build.sh install; P=ScreenSaver; [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 26 ] && P=Wallpaper
settings() { open "x-apple.systempreferences:com.apple.$P-Settings.extension"; sleep 10; /tmp/ax press "Screen Saver"; sleep 5; }
again() { /tmp/ax press "Done"; sleep 4; /tmp/ax press "Screen Saver"; sleep 6; }
bad=0; try() { echo "== options $1"; /tmp/ax press "Options"; sleep 4; shot "options$1"; /tmp/ax dump | grep "AXWindow \[My Saver" || { echo "FAIL: no options window"; bad=1; }; /tmp/ax press "$2"; sleep 2; }
settings; /tmp/ax scroll 620 520; sleep 2; for i in 1 2 3 4; do /tmp/ax press "Show All: Other" && break; sleep 5; done; sleep 4
/tmp/ax scroll 620 520; sleep 1; /tmp/ax click "My Saver"; sleep 7; shot picked
try 1 "Отмена"; again; shot again; try 2 "OK"; again; try 3 "Отмена"
echo "== System Settings closed with the options open"; /tmp/ax press "Options"; sleep 3; osascript -e 'quit app "System Settings"'; sleep 3; settings; try 4 "Отмена"
echo "== the saver itself"; open -a ScreenSaverEngine; sleep 7; shot saver; /tmp/ax wake; sleep 4; pgrep -lf legacyScreenSaver
log show --last 5m --predicate 'eventMessage CONTAINS "MySaver:"' --style compact | grep -v "log run" | cut -c1-160; exit $bad
