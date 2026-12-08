#!/bin/bash
# The gate: macOS build with warnings as errors, tests, an iOS build, and the gallery bundle.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p build/validation
echo "typography"
scripts/lint-typography.sh
echo "macOS build"
swift build --build-tests -Xswiftc -warnings-as-errors > build/validation/build.log 2>&1 || { tail -80 build/validation/build.log; exit 1; }
echo "tests"
swift test --skip-build > build/validation/test.log 2>&1 || { tail -100 build/validation/test.log; exit 1; }
echo "iOS build"
xcodebuild build -scheme SwiftUIKit -destination 'generic/platform=iOS Simulator' \
    -derivedDataPath build/ios SWIFT_TREAT_WARNINGS_AS_ERRORS=YES -quiet > build/validation/ios.log 2>&1 \
    || { grep -E "error|warning" build/validation/ios.log | head -60; exit 1; }
echo "gallery bundle"
APP="$(scripts/bundle-gallery.sh --skip-build)"
codesign --verify --deep --strict "$APP"
echo "validation passed"
