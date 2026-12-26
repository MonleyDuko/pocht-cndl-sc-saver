#!/bin/bash
# Opens System Settings on the test Mac, picks the screen saver and opens its Options several times.
cd "$(dirname "$0")"; clang -fobjc-arc ax.m -o /tmp/ax -framework Cocoa || exit 1
shot() { screencapture -x /tmp/s.png; sips -Z 1000 -s format jpeg -s formatOptions 45 /tmp/s.png --out /tmp/s.jpg >/dev/null; echo "SHOT $1"; base64 -i /tmp/s.jpg | fold -w 4000; echo "ENDSHOT"; }
procs() { ps axo pid,etime,command | grep -i "screensaver" | grep -v grep | cut -c1-170; }
CANDELA_ZIP="$PWD/../mac/build/CandelaASCII.saver.zip" CANDELA_QUIET=1 bash ../install.sh
if [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 26 ]; then open "x-apple.systempreferences:com.apple.Wallpaper-Settings.extension"; else open "x-apple.systempreferences:com.apple.ScreenSaver-Settings.extension"; fi
sleep 10
/tmp/ax press "Screen Saver"; sleep 5
/tmp/ax scroll 620 520; sleep 2
ls -la ~/Library/Screen\ Savers
for i in 1 2 3 4; do /tmp/ax press "Show All: Other" && break; sleep 5; done; sleep 4
/tmp/ax scroll 620 520; sleep 1; /tmp/ax click "Candela ASCII"; sleep 7; shot picked; procs
/tmp/ax dump | grep -vE "com.apple|isRemote|AXOpaque" | tail -40
try() { echo "== options $1"; /tmp/ax press "Options"; sleep 4; shot "options$1"; /tmp/ax dump | grep -E "AXSheet|OK|Отмена|Options|Музыка"; /tmp/ax press "$2"; sleep 3; procs; }
try 1 "Отмена"; try 2 "Отмена"; try 3 "OK"; try 4 "OK"
echo "== after the saver has run"; open -a ScreenSaverEngine; sleep 8; procs; killall ScreenSaverEngine; sleep 4; procs; try 5 "Отмена"; try 6 "Отмена"
log show --last 4m --predicate 'eventMessage CONTAINS "CandelaASCII:"' --style compact 2>/dev/null | cut -c1-300 | tail -60
