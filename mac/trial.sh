#!/bin/bash
# Builds the same screen saver under another name, "Candela ASCII Keys", so that it can be tried beside the ordinary one: own file, class, settings, helper and port.
# Results: trial/CandelaASCII-Keys.saver.zip and trial/install.sh
set -euo pipefail
cd "$(dirname "$0")/.."; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cp -R mac assets sound install.sh "$T/"; rm -rf "$T/mac/build"
sed -i '' -e 's/CandelaASCII/CandelaASCII-Keys/g' -e 's/Candela ASCII/Candela ASCII Keys/g' -e 's/CandelaAsciiView/CandelaKeysView/g' -e 's/local\.candela\.ascii/local.candela.asciikeys/g' -e 's/47317/47318/g' \
  "$T"/mac/{CandelaView.m,keys.m,keys.plist,Info.plist,build.sh,test.m} "$T/install.sh"
sed -i '' -e 's|/raw/download/|/raw/claude/project-thread-1kb06j/trial/|' -e 's|/main/install.sh|/claude/project-thread-1kb06j/trial/install.sh|' "$T/install.sh"
bash "$T/mac/build.sh"; mkdir -p trial; cp "$T/mac/build/CandelaASCII-Keys.saver.zip" "$T/install.sh" trial/; chmod +x trial/install.sh; shasum -a 256 trial/*
