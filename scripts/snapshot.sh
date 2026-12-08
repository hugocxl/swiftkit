#!/bin/bash
# Captures one gallery entry or composition as a PNG with real system materials.
#   scripts/snapshot.sh <out.png> [--entry <id> | --composition <id>] [--appearance light|dark]
# Builds the bundle first unless SKIP_BUILD=1. The window shows on screen for about two seconds.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:?output png required}"; shift
if [ "${SKIP_BUILD:-0}" = 1 ]; then APP="$("$ROOT/scripts/bundle-gallery.sh" --skip-build)"; else APP="$("$ROOT/scripts/bundle-gallery.sh")"; fi
IDFILE="$(mktemp -t swiftuikit-window)"; rm -f "$IDFILE"
"$APP/Contents/MacOS/SwiftUIKitGallery" --window-id-file "$IDFILE" "$@" -ApplePersistenceIgnoreState YES >/dev/null 2>&1 &
PID=$!
for _ in $(seq 1 50); do [ -s "$IDFILE" ] && break; sleep 0.2; done
WID="$(cat "$IDFILE" 2>/dev/null || echo 0)"
if [ "$WID" != 0 ]; then screencapture -x -o -l "$WID" "$OUT"; fi
kill "$PID" 2>/dev/null || true; wait "$PID" 2>/dev/null || true
rm -f "$IDFILE"
[ -s "$OUT" ] && echo "$OUT" || { echo "snapshot failed" >&2; exit 1; }
