#!/bin/bash
# Packs the finished mac/build/CandelaASCII.saver into mac/build/CandelaASCII.pkg, an installer to double-click. Not signed: Apple asks 99 dollars a year for that.
set -euo pipefail
cd "$(dirname "$0")"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; V=$(plutil -extract CFBundleShortVersionString raw Info.plist)
mkdir "$T/root"; ditto build/CandelaASCII.saver "$T/root/CandelaASCII.saver"
pkgbuild --analyze --root "$T/root" "$T/parts.plist"; plutil -replace 0.BundleIsRelocatable -bool NO "$T/parts.plist"           # always into the same folder
pkgbuild --root "$T/root" --component-plist "$T/parts.plist" --scripts pkg/scripts --identifier local.candela.ascii.pkg --version "$V" --install-location "/Library/Screen Savers" "$T/part.pkg"
productbuild --distribution pkg/distribution.xml --resources pkg/resources --package-path "$T" --version "$V" build/CandelaASCII.pkg; ls -la build/CandelaASCII.pkg
