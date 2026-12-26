#!/bin/sh
# Adds Vein to the app menu of this user. Run it in the folder with the vein program.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
bin="$HOME/.local/bin"
share="${XDG_DATA_HOME:-$HOME/.local/share}"
mkdir -p "$bin" "$share/applications" "$share/icons/hicolor/512x512/apps"
install -m 755 "$here/vein" "$bin/vein"
install -m 644 "$here/vein.png" "$share/icons/hicolor/512x512/apps/vein.png"
sed "s|^Exec=.*|Exec=\"$bin/vein\"|" "$here/vein.desktop" > "$share/applications/vein.desktop"
echo "Installed $bin/vein"
