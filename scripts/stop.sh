#!/bin/bash
# Quits this checkout's gallery app by bundle ID, never by name.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/scripts/worktree.sh" com.hugocxl.swiftuikit.gallery "SwiftUI Kit Gallery"
osascript -e "if application id \"$WT_BUNDLE_ID\" is running then tell application id \"$WT_BUNDLE_ID\" to quit" >/dev/null
