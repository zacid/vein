#!/bin/sh
# Makes dist/Vein.app and dist/vein-macos-arm64.zip from ./vein.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
app=dist/Vein.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp vein "$app/Contents/MacOS/vein"
cp tools/vein.icns "$app/Contents/Resources/vein.icns"
cp LICENSE "$app/Contents/Resources/LICENSE"
cat > "$app/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Vein</string>
<key>CFBundleDisplayName</key><string>Vein</string>
<key>CFBundleIdentifier</key><string>io.github.zacid.vein</string>
<key>CFBundleExecutable</key><string>vein</string>
<key>CFBundleIconFile</key><string>vein</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$version</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>LSApplicationCategoryType</key><string>public.app-category.developer-tools</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF
plutil -lint "$app/Contents/Info.plist"
# An ad-hoc signature. Apple silicon refuses programs without one. It does not replace notarization.
codesign --force --sign - "$app"
codesign --verify --strict "$app"
ditto -c -k --keepParent "$app" dist/vein-macos-arm64.zip
