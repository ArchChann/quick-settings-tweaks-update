#!/usr/bin/env bash
set -euo pipefail

UUID="quick-settings-tweaks@qwreey"
EXT_DIR="${HOME}/.local/share/gnome-shell/extensions/${UUID}"
ZIP_OUT="target/${UUID}.shell-extension.zip"
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

cd "$SCRIPT_DIR"

usage() {
	cat <<EOF
Quick Settings Tweaks — Automated Installer (GNOME 48–51)

Usage:
  ./setup.sh              Build from source, install, compile schemas, and enable
  ./setup.sh --zip FILE   Install from a pre-built zip file (no Node.js required)
  ./setup.sh --uninstall  Disable and remove the extension
  ./setup.sh --help       Show this help message
EOF
}

require_cmd() {
	local cmd="$1"
	if ! command -v "$cmd" >/dev/null 2>&1; then
		echo "Error: '$cmd' is not installed or not in PATH."
		echo
		echo "Install required packages:"
		echo "  Arch Linux:    sudo pacman -S nodejs npm gnome-shell glib2 gettext unzip"
		echo "  Fedora:        sudo dnf install nodejs npm gnome-shell glib2 gettext unzip"
		echo "  Ubuntu/Debian: sudo apt install nodejs npm gnome-shell libglib2.0-bin gettext unzip"
		exit 1
	fi
}

install_from_zip() {
	local zip_file="$1"
	if [ ! -f "$zip_file" ]; then
		echo "Error: zip file not found: $zip_file"
		exit 1
	fi

	require_cmd unzip
	require_cmd glib-compile-schemas

	echo "==> Installing $UUID to $EXT_DIR"
	rm -rf "$EXT_DIR"
	mkdir -p "$EXT_DIR"
	unzip -q -o "$zip_file" -d "$EXT_DIR"

	# Handle zips that contain a single top-level directory
	if [ ! -f "$EXT_DIR/metadata.json" ]; then
		local nested
		nested="$(find "$EXT_DIR" -maxdepth 2 -name metadata.json -print -quit)"
		if [ -n "$nested" ]; then
			local nested_dir
			nested_dir="$(dirname "$nested")"
			cp -a "$nested_dir"/. "$EXT_DIR"/
			rm -rf "$nested_dir"
		fi
	fi

	if [ ! -f "$EXT_DIR/metadata.json" ]; then
		echo "Error: metadata.json not found in extracted archive."
		exit 1
	fi

	echo "==> Compiling GSettings schema"
	glib-compile-schemas "$EXT_DIR/schemas"

	if command -v gnome-extensions >/dev/null 2>&1; then
		echo "==> Enabling extension"
		gnome-extensions enable "$UUID" || echo "Note: Could not enable right now. Enable it after logging back in."
	fi

	echo
	echo "Done! Log out and log back in to your GNOME session for changes to take effect."
	echo "If you encounter issues, inspect logs with:"
	echo "  journalctl /usr/bin/gnome-shell -n 50 --no-pager | grep -i -E 'qstweaks|quick-settings-tweaks|error'"
}

build_and_install() {
	require_cmd node
	require_cmd npm
	require_cmd glib-compile-schemas
	require_cmd gnome-extensions

	if [ ! -d "node_modules" ]; then
		echo "==> Installing Node.js dependencies"
		npm install
	fi

	echo "==> Building extension"
	./install.sh build

	echo "==> Installing extension"
	gnome-extensions install "$ZIP_OUT" --force

	if [ -d "$EXT_DIR/schemas" ] && [ ! -f "$EXT_DIR/schemas/gschemas.compiled" ]; then
		echo "==> Compiling GSettings schema"
		glib-compile-schemas "$EXT_DIR/schemas"
	fi

	echo "==> Enabling extension"
	gnome-extensions enable "$UUID" || echo "Note: Could not enable right now. Enable it after logging back in."

	echo
	echo "Done! Log out and log back in to your GNOME session for changes to take effect."
}

uninstall_ext() {
	if command -v gnome-extensions >/dev/null 2>&1; then
		gnome-extensions disable "$UUID" >/dev/null 2>&1 || true
	fi
	if [ -d "$EXT_DIR" ]; then
		rm -rf "$EXT_DIR"
		echo "Removed $EXT_DIR"
	else
		echo "Extension is not installed at $EXT_DIR"
	fi
}

case "${1:-}" in
	"")
		build_and_install
		;;
	"--zip")
		if [ -z "${2:-}" ]; then
			echo "Error: --zip requires a path to the zip file."
			usage
			exit 1
		fi
		install_from_zip "$2"
		;;
	"--uninstall")
		uninstall_ext
		;;
	"-h"|"--help")
		usage
		;;
	*)
		echo "Unknown option: $1"
		usage
		exit 1
		;;
esac
