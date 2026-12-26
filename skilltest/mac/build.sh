#!/bin/bash
# Builds mac/build/MySaver.saver for Apple silicon and Intel with a free (ad hoc) signature. With "install" also installs it for this user.
set -euo pipefail
cd "$(dirname "$0")"; rm -rf build; S=build/MySaver.saver; mkdir -p $S/Contents/MacOS $S/Contents/Resources Resources
clang -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -O2 -fobjc-arc -Wall -Wextra -bundle SaverView.m -o $S/Contents/MacOS/MySaver -framework Cocoa -framework ScreenSaver -framework QuartzCore
cp Info.plist $S/Contents/; cp -R Resources/. $S/Contents/Resources/
codesign --force --sign - $S; codesign --verify --strict $S
if [ "${1:-}" = install ]; then
  D="$HOME/Library/Screen Savers"; mkdir -p "$D"; rm -rf "$D/MySaver.saver"; ditto $S "$D/MySaver.saver"
  killall legacyScreenSaver >/dev/null 2>&1 || true        # forget the previous version
fi
