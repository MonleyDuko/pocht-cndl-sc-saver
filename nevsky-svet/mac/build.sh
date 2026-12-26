#!/bin/bash
# Builds mac/build/NevskySvetASCII.saver for Apple silicon and Intel, with a free (ad hoc) signature. Needs the Xcode command line tools.
set -euo pipefail
cd "$(dirname "$0")"; rm -rf build; B=build/NevskySvetASCII.saver/Contents; mkdir -p $B/MacOS $B/Resources
clang -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -O2 -fobjc-arc -Wall -Wextra -Wno-deprecated-declarations -bundle CandelaView.m music.c -o $B/MacOS/NevskySvetASCII \
  -framework Cocoa -framework ScreenSaver -framework QuartzCore -framework IOSurface -framework Metal -framework AudioToolbox
cp Info.plist $B/; cp metal/*.metal ../assets/*.png ../assets/*.jpg $B/Resources/
codesign --force --sign - build/NevskySvetASCII.saver; codesign --verify --strict --verbose=2 build/NevskySvetASCII.saver
ditto -c -k --keepParent build/NevskySvetASCII.saver build/NevskySvetASCII.saver.zip; ls -la build
