#!/bin/bash
# Snapshots every gallery entry (dark and light at 320 pt, dark at 260 pt) and every composition
# window (dark and light) into <dir>. Takes several minutes; windows flash on screen.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIR="${1:?output directory required}"
mkdir -p "$DIR"
APP="$("$ROOT/scripts/bundle-gallery.sh")"
SIZE="--window-size 1500x1050"
"$APP/Contents/MacOS/SwiftUIKitGallery" --list | while read -r id kind; do
    if [ "$kind" = composition ]; then
        for a in dark light; do
            SKIP_BUILD=1 "$ROOT/scripts/snapshot.sh" "$DIR/$id-window-$a.png" --composition "$id" --appearance "$a" $SIZE >/dev/null 2>&1 || echo "failed $id $a" >&2
        done
    fi
    for a in dark light; do
        SKIP_BUILD=1 "$ROOT/scripts/snapshot.sh" "$DIR/$id-$a.png" --entry "$id" --appearance "$a" $SIZE >/dev/null 2>&1 || echo "failed $id $a" >&2
    done
    SKIP_BUILD=1 "$ROOT/scripts/snapshot.sh" "$DIR/$id-dark-260.png" --entry "$id" --appearance dark --column-width 260 $SIZE >/dev/null 2>&1 || echo "failed $id 260" >&2
done
ls "$DIR" | wc -l
