#!/usr/bin/env bash
# Builds the plugin and writes dist/djvu-reader-<version>.znplugin: a zip holding manifest.json (with the
# sha256 of plugin.wasm pinned, as Zinc's plugin-kit does) and plugin.wasm. Install that file in Zinc from
# Settings > Plugins > Install Plugin...
#
# Needs: cargo with the wasm32-wasip2 target, zip, and shasum or sha256sum (macOS and Linux have them).
set -euo pipefail
cd "$(dirname "$0")/.."

cargo build --release --target wasm32-wasip2

version=$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' manifest.json | head -n 1)
[ -n "$version" ] || { echo "no version in manifest.json" >&2; exit 1; }

stage=dist/stage
rm -rf "$stage"
mkdir -p "$stage"
cp target/wasm32-wasip2/release/zinc_djvu_reader.wasm "$stage/plugin.wasm"

if command -v sha256sum >/dev/null 2>&1; then
  sha=$(sha256sum "$stage/plugin.wasm" | cut -d ' ' -f 1)
else
  sha=$(shasum -a 256 "$stage/plugin.wasm" | cut -d ' ' -f 1)
fi

# Pin the checksum in "main" (the manifest is ours, so its "main" line has a known shape).
sed "s/\"language\": \"rust\" }/\"language\": \"rust\", \"sha256\": \"$sha\" }/" manifest.json > "$stage/manifest.json"
grep -q "\"sha256\": \"$sha\"" "$stage/manifest.json" || { echo "could not add sha256 to manifest.json" >&2; exit 1; }

out="dist/djvu-reader-$version.znplugin"
rm -f "$out"
(cd "$stage" && zip -X -q "../$(basename "$out")" manifest.json plugin.wasm)
rm -rf "$stage"
echo "$out"
