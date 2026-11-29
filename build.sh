#!/bin/bash
# Builds "build/Tiny Tenants.app" as a universal (Apple silicon + Intel) binary.
# No Xcode project needed: just the command line tools.
#
#   ./build.sh                 ad-hoc signed, for running locally
#   SIGN_ID="Developer ID Application: Your Name (TEAMID)" ./build.sh
#                              signed with hardened runtime, ready for notarization
set -euo pipefail
cd "$(dirname "$0")"

NAME="Tiny Tenants"
EXEC="TinyTenants"
BUNDLE_ID="${BUNDLE_ID:-com.biggypanda.TinyTenants}"
VERSION="${VERSION:-1.0.0}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
APP="build/$NAME.app"

rm -rf "$APP" build/AppIcon.iconset build/arm64 build/x86_64
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/arm64 build/x86_64

for arch in arm64 x86_64; do
    swiftc -O -swift-version 5 -target "$arch-apple-macos14.0" Sources/*.swift -o "build/$arch/$EXEC"
done
lipo -create build/arm64/$EXEC build/x86_64/$EXEC -output "$APP/Contents/MacOS/$EXEC"

"$APP/Contents/MacOS/$EXEC" --iconset build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>$NAME</string>
    <key>CFBundleDisplayName</key><string>$NAME</string>
    <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
    <key>CFBundleExecutable</key><string>$EXEC</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>$BUILD_NUMBER</string>
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.entertainment</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSHumanReadableCopyright</key><string>Open source under the MIT License.</string>
    <key>ITSAppUsesNonExemptEncryption</key><false/>
</dict>
</plist>
PLIST

if [[ -n "${SIGN_ID:-}" ]]; then
    codesign --force --options runtime --timestamp --entitlements TinyTenants.entitlements --sign "$SIGN_ID" "$APP"
else
    codesign --force --entitlements TinyTenants.entitlements --sign - "$APP"
fi
echo "OK: $APP"
