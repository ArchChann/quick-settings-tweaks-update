#!/usr/bin/env bash
set -euo pipefail

UUID="quick-settings-tweaks@qwreey"
GETTEXT_DOMAIN="quick-settings-tweaks"
OUT_DIR="target/out"
ZIP_OUT="target/${UUID}.shell-extension.zip"
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

cd "$SCRIPT_DIR"

require_cmd() {
	local cmd="$1"
	if ! command -v "$cmd" >/dev/null 2>&1; then
		echo "Error: '$cmd' is not installed or not in PATH."
		exit 1
	fi
}

require_cmd node
require_cmd npm
require_cmd zip

if [ ! -d "node_modules" ]; then
	echo "==> Installing Node.js dependencies"
	npm install
fi

echo "==> Cleaning previous build"
rm -rf "$OUT_DIR" target/tsc target/.tsbuildinfo "$ZIP_OUT"
mkdir -p "$OUT_DIR"

echo "==> Compiling TypeScript"
npx tsc --noCheck
cp -r target/tsc/* "$OUT_DIR"

echo "==> Compiling Sass stylesheet"
npx sass --no-source-map src/stylesheet.scss:"$OUT_DIR/stylesheet.css"
sed $'s/^  /\t/g' -i "$OUT_DIR/stylesheet.css"

echo "==> Copying metadata, schemas, and media"
cp metadata.json "$OUT_DIR"
cp -r schemas "$OUT_DIR"
cp -r media "$OUT_DIR"

if [ -d "target/contributors" ]; then
	cp -r target/contributors "$OUT_DIR/media"
else
	mkdir -p "$OUT_DIR/media/contributors"
	echo "[]" > "$OUT_DIR/media/contributors/data.json"
fi

# Update config version metadata
VERSION="${VERSION:-$(git branch --show-current 2>/dev/null || echo "unknown")}"
sed "s/version: \"unknown\"/version: \"${VERSION}\"/" -i "$OUT_DIR/config.js"
if [ -n "${BUILD_NUMBER:-}" ]; then
	sed "s/buildNumber: 0/buildNumber: ${BUILD_NUMBER}/" -i "$OUT_DIR/config.js"
fi

echo "==> Reindenting JavaScript output"
mapfile -t js_files < <(find "$OUT_DIR" -type f -name "*.js")
if [ "${#js_files[@]}" -gt 0 ]; then
	node scripts/reindent.js -- "${js_files[@]}"
fi

# Compile translations if msgfmt is available (optional)
if command -v msgfmt >/dev/null 2>&1 && [ -d "po" ]; then
	echo "==> Compiling translations"
	for po_file in po/*.po; do
		[ -f "$po_file" ] || continue
		lang="$(basename "$po_file" .po)"
		mkdir -p "$OUT_DIR/locale/${lang}/LC_MESSAGES"
		msgfmt "$po_file" -o "$OUT_DIR/locale/${lang}/LC_MESSAGES/${GETTEXT_DOMAIN}.mo"
	done
else
	echo "==> Skipping translations (msgfmt not found)"
fi

# Compile GSettings schema if glib-compile-schemas is available (optional)
if command -v glib-compile-schemas >/dev/null 2>&1; then
	echo "==> Compiling GSettings schemas"
	glib-compile-schemas "$OUT_DIR/schemas"
else
	echo "==> Skipping schema compilation (glib-compile-schemas not found; compile on target GNOME machine)"
fi

echo "==> Packing extension archive"
(
	cd "$OUT_DIR"
	zip -q -r "../${UUID}.shell-extension.zip" .
)

echo
echo "Done! Built: ${ZIP_OUT}"
