#!/bin/bash
# Components draw text only through the five text styles (Foundations/Typography.swift).
# Fails on any font, weight or bold call elsewhere in the library or the gallery.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HITS="$(grep -rnE '\.font\(|\.fontWeight\(|\.bold\(|\.italic\(|Font\.system|\.system\(size' "$ROOT/Sources/SwiftUIKit" "$ROOT/Examples" \
    | grep -v '/Foundations/Typography.swift:' || true)"
if [ -n "$HITS" ]; then
    echo "Text must use a TextRole (KitText or .textRole); found:" >&2
    echo "$HITS" >&2
    exit 1
fi
