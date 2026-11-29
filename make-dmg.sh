#!/bin/bash
# Builds, signs, (optionally) notarizes and packages "Tiny Tenants" into a DMG.
#
#   SIGN_ID="Developer ID Application: Your Name (TEAMID)" ./make-dmg.sh
#
# To notarize, store credentials once with:
#   xcrun notarytool store-credentials tinytenants-notary --apple-id you@example.com --team-id TEAMID
# then run with NOTARY_PROFILE=tinytenants-notary.
set -euo pipefail
cd "$(dirname "$0")"

VERSION="${VERSION:-1.0.0}"
./build.sh
APP="build/Tiny Tenants.app"
DMG="build/TinyTenants-$VERSION.dmg"
STAGE="build/dmg"

rm -rf "$STAGE" "$DMG"
mkdir -p "$STAGE"
ditto "$APP" "$STAGE/Tiny Tenants.app"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "Tiny Tenants" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
rm -rf "$STAGE"

if [[ -n "${SIGN_ID:-}" ]]; then
    codesign --force --timestamp --sign "$SIGN_ID" "$DMG"
fi
if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
    xcrun stapler staple "$DMG"
fi
echo "OK: $DMG"
