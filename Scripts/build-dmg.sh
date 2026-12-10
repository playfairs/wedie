#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_PATH="$ROOT/.build/wedie.app"
DMG_PATH="$ROOT/dist/Wedie.dmg"

if ! command -v hdiutil >/dev/null 2>&1; then
    echo "hdiutil is required to build the macOS disk image" >&2
    exit 1
fi

"$ROOT/Scripts/build-app.sh"

STAGING_PATH="$(mktemp -d "$ROOT/.build/wedie-dmg.XXXXXX")"
trap 'rm -R "$STAGING_PATH"' EXIT

mkdir -p "$ROOT/dist"
ditto "$APP_PATH" "$STAGING_PATH/Wedie.app"
ln -s /Applications "$STAGING_PATH/Applications"

hdiutil create \
    -volname "Wedie" \
    -srcfolder "$STAGING_PATH" \
    -ov \
    -format UDZO \
    "$DMG_PATH"
