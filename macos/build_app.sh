#!/bin/bash
# Builds "Thermal Picture Print.app" and installs it in ~/Applications.
# The app runs the script and venv in this folder, so edits to the Python code
# take effect the next time it opens. Run this again only if the folder moves,
# the venv's Python version changes, or something in macos/ changes.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
name="Thermal Picture Print"
app="$HOME/Applications/$name.app"
python="$repo/venv/bin/python3"
build="$(mktemp -d)"
trap 'rm -rf "$build"' EXIT

base="$("$python" -c 'import sys; print(sys.base_prefix)')"
include="$("$python" -c 'import sysconfig; print(sysconfig.get_path("include"))')"
new="$build/$name.app"
mkdir -p "$new/Contents/MacOS" "$new/Contents/Resources" "$build/AppIcon.iconset"

clang -O2 -Wall -DREPO_DIR="\"$repo\"" -I"$include" "$repo/macos/launcher.c" \
  "$base/Python" -framework CoreFoundation -o "$new/Contents/MacOS/$name"

"$python" "$repo/macos/make_icon.py" "$build/icon.png"
for size in 16 32 128 256 512; do
  sips -z $size $size "$build/icon.png" --out "$build/AppIcon.iconset/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) "$build/icon.png" --out "$build/AppIcon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$build/AppIcon.iconset" -o "$new/Contents/Resources/AppIcon.icns"

cat > "$new/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>$name</string>
  <key>CFBundleDisplayName</key><string>$name</string>
  <key>CFBundleExecutable</key><string>$name</string>
  <key>CFBundleIdentifier</key><string>local.thermal-picture-print</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST

codesign --force --sign - "$new"
mkdir -p "$HOME/Applications"
rm -rf "$app"
ditto "$new" "$app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
echo "Installed $app"
