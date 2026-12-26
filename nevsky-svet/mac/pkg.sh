#!/bin/bash
# Packs the finished mac/build/NevskySvetASCII.saver into mac/build/NevskySvetASCII.pkg, an installer to double-click. Not signed: Apple asks 99 dollars a year for that.
set -euo pipefail
cd "$(dirname "$0")"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; V=$(plutil -extract CFBundleShortVersionString raw Info.plist)
mkdir "$T/root"; ditto build/NevskySvetASCII.saver "$T/root/NevskySvetASCII.saver"
pkgbuild --analyze --root "$T/root" "$T/parts.plist"; plutil -replace 0.BundleIsRelocatable -bool NO "$T/parts.plist"           # always into the same folder
pkgbuild --root "$T/root" --component-plist "$T/parts.plist" --scripts pkg/scripts --identifier local.nevskysvet.ascii.pkg --version "$V" --install-location "/Library/Screen Savers" "$T/part.pkg"
productbuild --distribution pkg/distribution.xml --resources pkg/resources --package-path "$T" --version "$V" build/NevskySvetASCII.pkg; ls -la build/NevskySvetASCII.pkg
