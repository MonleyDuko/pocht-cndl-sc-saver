#!/bin/bash
# Opens System Settings on the test Mac, picks the screen saver and opens its Options several times.
cd "$(dirname "$0")"; clang -fobjc-arc ax.m -o /tmp/ax -framework Cocoa || exit 1
shot() { screencapture -x /tmp/s.png; sips -Z 1000 -s format jpeg -s formatOptions 45 /tmp/s.png --out /tmp/s.jpg >/dev/null; echo "SHOT $1"; base64 -i /tmp/s.jpg | fold -w 4000; echo "ENDSHOT"; }
procs() { ps axo pid,etime,command | grep -i "screensaver" | grep -v grep | cut -c1-170; }
CANDELA_ZIP="$PWD/../mac/build/CandelaASCII.saver.zip" CANDELA_QUIET=1 bash ../install.sh
if [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 26 ]; then open "x-apple.systempreferences:com.apple.Wallpaper-Settings.extension"; else open "x-apple.systempreferences:com.apple.ScreenSaver-Settings.extension"; fi
sleep 12; shot start; /tmp/ax dump | head -300
for s in "Screen Saver"; do /tmp/ax press "$s"; done; sleep 5; shot opened; /tmp/ax dump | head -400; procs
/tmp/ax click "Candela ASCII"; sleep 6; shot picked; procs
for i in 1 2 3; do echo "== options $i"; /tmp/ax press "Options"; sleep 4; shot "options$i"; /tmp/ax dump | grep -iE "sheet|OK|Отмена|Options" ; /tmp/ax press "Отмена" || /tmp/ax press "OK"; sleep 3; procs; done
log show --last 4m --predicate 'eventMessage CONTAINS "CandelaASCII" OR (process CONTAINS "legacyScreenSaver" AND (messageType == error OR messageType == fault))' --style compact 2>/dev/null | cut -c1-300 | tail -60
