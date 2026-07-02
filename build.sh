#!/bin/bash
# Build Cafezinho.app and install to /Applications
set -euo pipefail
cd "$(dirname "$0")"

APP=Cafezinho.app
swiftc -O -swift-version 5 main.swift -o Cafezinho

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
mv Cafezinho "$APP/Contents/MacOS/"
cp Info.plist "$APP/Contents/"
codesign --force --sign - "$APP"

DEST=/Applications
[ -w "$DEST" ] || { DEST="$HOME/Applications"; mkdir -p "$DEST"; }
rm -rf "$DEST/$APP"
cp -R "$APP" "$DEST/"
echo "Installed to $DEST/$APP"
