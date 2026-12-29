#!/bin/bash
# Builds mac/build/CandelaASCII.saver for Apple silicon and Intel, with a free (ad hoc) signature. Needs the Xcode command line tools.
set -euo pipefail
cd "$(dirname "$0")"; rm -rf build; B=build/CandelaASCII.saver/Contents; mkdir -p $B/MacOS $B/Resources
clang -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -O2 -fobjc-arc -Wall -Wextra -Wno-deprecated-declarations -bundle CandelaView.m music.c -o $B/MacOS/CandelaASCII \
  -framework Cocoa -framework ScreenSaver -framework QuartzCore -framework IOSurface -framework Metal -framework AudioToolbox
clang -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -O2 -fobjc-arc -Wall -Wextra keys.m -o $B/MacOS/keys -framework Foundation; codesign --force --sign - $B/MacOS/keys      # the light of the keyboard
cp Info.plist $B/; cp keys.plist $B/Resources/; cp metal/*.metal ../assets/*.png ../assets/*.jpg $B/Resources/
codesign --force --sign - build/CandelaASCII.saver; codesign --verify --strict --verbose=2 build/CandelaASCII.saver
ditto -c -k --keepParent build/CandelaASCII.saver build/CandelaASCII.saver.zip; ls -la build
