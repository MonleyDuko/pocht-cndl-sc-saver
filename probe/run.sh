#!/bin/bash
# may a sandboxed program, like a screen saver, reach the light of the keyboard: directly, and through the helper? Leaves only an empty ~/Library/Containers/local.candela.probe behind.
cd "$(dirname "$0")"; T=$(mktemp -d); P="$T/P.app/Contents"; mkdir -p "$P/MacOS"; L=local.candela.ascii.keys
trap 'launchctl bootout gui/$UID/$L 2>/dev/null; rm -rf "$T"' EXIT
clang -fobjc-arc -framework Foundation sandbox.m -o "$P/MacOS/P" && clang -Wall -fobjc-arc -framework Foundation ../mac/keys.m -o "$T/keys" || exit 1
cat > "$P/Info.plist" <<X
<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>local.candela.probe</string><key>CFBundleExecutable</key><string>P</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>
X
cat > "$T/e.plist" <<X
<plist version="1.0"><dict><key>com.apple.security.app-sandbox</key><true/><key>com.apple.security.network.client</key><true/><key>com.apple.security.temporary-exception.files.absolute-path.read-only</key><array><string>/</string></array>
<key>com.apple.security.temporary-exception.mach-lookup.global-name</key><array><string>com.apple.CARenderServer</string><string>com.apple.CoreDisplay.master</string><string>com.apple.nsurlstorage-cache</string><string>com.apple.ViewBridgeAuxiliary</string></array></dict></plist>
X
codesign -s - --entitlements "$T/e.plist" -f "$T/P.app"; echo "== direct"; "$P/MacOS/P" direct
sed "s|@PROGRAM@|$T/keys|" ../mac/keys.plist > "$T/$L.plist"; launchctl bootstrap gui/$UID "$T/$L.plist"; echo "bootstrap $?"
clang -fobjc-arc -framework Foundation level.m -o "$T/level"; echo "== helper"; "$T/level"; ( sleep 3; "$T/level"; sleep 1; "$T/level"; pgrep -fl "$T/keys" ) & "$P/MacOS/P"; wait; sleep 3; "$T/level"; sleep 12; echo "helper ended: $(pgrep -f "$T/keys" || echo yes)"
