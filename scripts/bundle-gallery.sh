#!/bin/bash
# Builds the gallery as a Mac app bundle in build/ and prints its path.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
source "$ROOT/scripts/worktree.sh" com.hugocxl.swiftuikit.gallery "SwiftUI Kit Gallery"
if [ "${1:-}" != --skip-build ]; then swift build --product SwiftUIKitGallery >&2; fi
BIN="$(swift build --show-bin-path)"
APP="$ROOT/build/${WT_APP_NAME}.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/SwiftUIKitGallery" "$APP/Contents/MacOS/SwiftUIKitGallery"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>${WT_BUNDLE_ID}</string>
<key>CFBundleName</key><string>${WT_APP_NAME}</string>
<key>CFBundleExecutable</key><string>SwiftUIKitGallery</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>CFBundleVersion</key><string>$(git rev-list --count HEAD 2>/dev/null || echo 1)</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --deep --sign - "$APP" >&2
echo "$APP"
