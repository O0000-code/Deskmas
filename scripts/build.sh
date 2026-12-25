#!/bin/sh
# Builds the app into dist, or into another folder: scripts/build.sh build/test. Needs Xcode 16 or newer (Swift and the Metal compiler) and the pictures in build/media.
set -e
cd "$(dirname "$0")/.."
[ -f build/media/list.json ] && [ "$(find build/media -name "*.heic" | wc -l)" -ge 526 ] || { echo "The pictures are missing: download media.zip from Releases and unzip it into build/."; exit 1; }
OUT="${1:-dist}"; mkdir -p build "$OUT"
EN=$(sed -n 's/^let appName = say("\(.*\)", "\(.*\)")$/\1/p' Sources/Deskmas/Tools.swift); ZH=$(sed -n 's/^let appName = say("\(.*\)", "\(.*\)")$/\2/p' Sources/Deskmas/Tools.swift); [ -n "$EN" ] && [ -n "$ZH" ] || { echo "no name found in Tools.swift"; exit 1; }          # the name stands in one place
swift build -c release > build/swift.log 2>&1 || { grep error build/swift.log; echo "build failed, see build/swift.log"; exit 1; }
APP="$OUT/$EN.app"; A="$APP/Contents"
rm -rf "$APP"; mkdir -p "$A/MacOS" "$A/Resources/en.lproj" "$A/Resources/zh-Hans.lproj"
sh scripts/metal.sh "$A/Resources/default.metallib"
cp .build/release/Deskmas "$A/MacOS/Deskmas"
# Keep the compiler's local build paths in .build, out of the distributed binary.
xcrun strip -S -x "$A/MacOS/Deskmas"
cp -R Resources/sound Resources/trim "$A/Resources/"
cp Resources/flakes.png Resources/look-*.jpg Resources/welcome.jpg Resources/AppIcon.icns "$A/Resources/"
cp NOTICE.md LICENSE "$A/Resources/"
cp -Rc build/media "$A/Resources/media" 2>/dev/null || cp -R build/media "$A/Resources/media"
echo '"CFBundleDisplayName" = "'"$EN"'";' > "$A/Resources/en.lproj/InfoPlist.strings"
echo '"CFBundleDisplayName" = "'"$ZH"'";' > "$A/Resources/zh-Hans.lproj/InfoPlist.strings"
cat > "$A/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>app.deskmas.Deskmas</string>
<key>CFBundleName</key><string>$EN</string>
<key>CFBundleDisplayName</key><string>$EN</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>zh-Hans</string></array>
<key>LSHasLocalizedDisplayName</key><true/>
<key>CFBundleExecutable</key><string>Deskmas</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0.3</string>
<key>CFBundleVersion</key><string>4</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
# Signed by name, not by content: then the Accessibility permission, which the snow on the Dock needs, survives a new build.
codesign --force --sign - -r="designated => identifier \"app.deskmas.Deskmas\"" "$APP" 2>/dev/null
codesign --verify --strict "$APP"
echo "$APP"
