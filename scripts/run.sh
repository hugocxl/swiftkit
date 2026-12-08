#!/bin/bash
# Builds and opens this checkout's gallery app.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
"$ROOT/scripts/stop.sh" >/dev/null 2>&1 || true
APP="$("$ROOT/scripts/bundle-gallery.sh" "$@")"
open -n "$APP"
