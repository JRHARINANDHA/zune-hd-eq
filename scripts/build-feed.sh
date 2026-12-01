#!/bin/bash
# Rebuild feed/ from the current package (manifest + binaries).
# Requires LYRA_ROOT. Optional FEED_BASE_URL (default: GitHub Pages placeholder).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -z "${LYRA_ROOT:-}" ]]; then
    echo "Set LYRA_ROOT to a Project Lyra checkout." >&2
    exit 2
fi
BASE_URL="${FEED_BASE_URL:-https://jrharinandha.github.io/zune-hd-eq}"
PKG="$ROOT/out/eq"
if [[ ! -f "$PKG/manifest.json" || ! -f "$PKG/eqd.exe" || ! -f "$PKG/eq-live.axf" ]]; then
    echo "Missing $PKG (need manifest.json, eqd.exe, eq-live.axf). Run ./build.sh or copy a package there." >&2
    exit 2
fi
OUT="$ROOT/feed"
rm -rf "$OUT"
mkdir -p "$OUT"
python3 "$LYRA_ROOT/modkit/mod-apply.py" feed --no-build \
    --out "$OUT" --base-url "$BASE_URL" "$PKG"
# Also refresh release assets from the same package
mkdir -p "$ROOT/releases"
cp -f "$OUT"/mods/eq-*.zmod "$ROOT/releases/"
(cd "$ROOT/releases" && sha256sum eq-*.zmod > SHA256SUMS)
echo "Feed base URL: $BASE_URL"
