#!/bin/sh
# Builds the web app into ../back/web-dist, which the backend serves at /app.
set -e
cd "$(dirname "$0")/.."
FLUTTER="${FLUTTER:-$HOME/development/flutter-stable/bin/flutter}"
"$FLUTTER" build web --release --no-wasm-dry-run --base-href /app/ --dart-define=ENV=prod
OUT="${OUT:-../back/web-dist}"
rm -rf "$OUT"
cp -R build/web "$OUT"
# Flutter loads its renderer from Google's CDN, so the 30 MB local copy is dead weight.
rm -rf "$OUT/canvaskit" "$OUT"/*.map
rm -f "$OUT/assets/.env.dev" "$OUT/assets/.env.staging" "$OUT/.last_build_id"
du -sh "$OUT"
