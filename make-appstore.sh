#!/bin/bash
# Builds a signed installer package for the Mac App Store:
#   build/TinyTenants-<version>.pkg
#
# Needs, in your keychain and on disk:
#   - an "Apple Distribution" certificate (signs the app)
#   - a "3rd Party Mac Developer Installer" / "Mac Installer Distribution" certificate (signs the pkg)
#   - a Mac App Store provisioning profile for the bundle ID, saved as
#     appstore/TinyTenants.provisionprofile (or pass PROFILE=/path/to/file)
#
#   VERSION=1.0.0 BUILD_NUMBER=1 ./make-appstore.sh
#
# Upload the pkg with Apple's Transporter app, or:
#   xcrun altool --upload-app --type macos --file build/TinyTenants-1.0.0.pkg --apiKey KEY --apiIssuer ISSUER
set -euo pipefail
cd "$(dirname "$0")"

VERSION="${VERSION:-1.0.0}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
BUNDLE_ID="${BUNDLE_ID:-com.biggypanda.TinyTenants}"
PROFILE="${PROFILE:-appstore/TinyTenants.provisionprofile}"
APP="build/Tiny Tenants.app"
PKG="build/TinyTenants-$VERSION.pkg"

[[ -f "$PROFILE" ]] || { echo "Missing provisioning profile: $PROFILE" >&2; exit 1; }

APP_ID="${APP_SIGN_ID:-$(security find-identity -v -p codesigning | sed -n 's/.*"\(Apple Distribution: [^"]*\)".*/\1/p' | head -1)}"
PKG_ID="${PKG_SIGN_ID:-$(security find-identity -v -p basic | grep -oE '"(3rd Party Mac Developer Installer|Mac Installer Distribution): [^"]*"' | tr -d '"' | head -1)}"
[[ -n "$APP_ID" ]] || { echo "No 'Apple Distribution' certificate in the keychain." >&2; exit 1; }
[[ -n "$PKG_ID" ]] || { echo "No Mac installer distribution certificate in the keychain." >&2; exit 1; }

# The team ID is the last parenthesised part of the certificate name.
TEAM_ID="$(sed -n 's/.*(\([A-Z0-9]*\))$/\1/p' <<<"$APP_ID")"

VERSION="$VERSION" BUILD_NUMBER="$BUILD_NUMBER" BUNDLE_ID="$BUNDLE_ID" ./build.sh

cp "$PROFILE" "$APP/Contents/embedded.provisionprofile"
# Downloaded files carry com.apple.quarantine, which App Store Connect rejects (error 91109).
xattr -cr "$APP"

ENT="build/appstore.entitlements"
cat > "$ENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key><true/>
    <key>com.apple.application-identifier</key><string>$TEAM_ID.$BUNDLE_ID</string>
    <key>com.apple.developer.team-identifier</key><string>$TEAM_ID</string>
</dict>
</plist>
PLIST

codesign --force --timestamp --entitlements "$ENT" --sign "$APP_ID" "$APP"
codesign --verify --strict --verbose=2 "$APP"

rm -f "$PKG"
productbuild --component "$APP" /Applications --sign "$PKG_ID" "$PKG"
pkgutil --check-signature "$PKG" | head -3
echo "OK: $PKG"
