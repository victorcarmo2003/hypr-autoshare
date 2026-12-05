#!/usr/bin/env bash
# Installs hypr-autoshare into ~/.local/bin and hooks it into xdg-desktop-portal-hyprland.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

for dep in hyprctl jq; do
    command -v "$dep" >/dev/null || { echo "missing dependency: $dep" >&2; exit 1; }
done

BIN_DIR="${HYPR_AUTOSHARE_BIN_DIR:-$HOME/.local/bin}"
mkdir -p "$BIN_DIR"
install -m 755 bin/hypr-autoshare "$BIN_DIR/hypr-autoshare"
echo "Copied to $BIN_DIR/hypr-autoshare"

"$BIN_DIR/hypr-autoshare" install
echo
echo "Next: hypr-autoshare identify   (focus the app, see what to whitelist)"
