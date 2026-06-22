#!/bin/bash
set -e

APP_NAME="BYOS"
APP_BUNDLE="$APP_NAME.app"
BUNDLE_ID="kr.byos.app"
BUILD_DIR=".build/debug"

# Icon source — look for byos-icon-1.svg next to this script, then one level up
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ICON_SRC=""
for candidate in "$SCRIPT_DIR/byos-icon-1.svg" "$SCRIPT_DIR/../byos-icon-1.svg"; do
  [ -f "$candidate" ] && ICON_SRC="$candidate" && break
done

echo "── Building Swift package..."
swift build

echo "── Creating .app bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# SPM resource bundle must live next to the binary for Bundle.module to resolve
SPMB="$BUILD_DIR/${APP_NAME}_${APP_NAME}.bundle"
[ -d "$SPMB" ] && cp -R "$SPMB" "$APP_BUNDLE/Contents/MacOS/"

# ── App icon ──────────────────────────────────────────────────────────────
if [ -n "$ICON_SRC" ]; then
  echo "── Generating app icon from $ICON_SRC ..."
  ICONSET="/tmp/${APP_NAME}.iconset"
  rm -rf "$ICONSET" && mkdir -p "$ICONSET"

  # sips renders SVG natively — better quality than qlmanage at small sizes
  for size in 16 32 128 256 512; do
    sips -s format png -z $size $size "$ICON_SRC" \
         --out "$ICONSET/icon_${size}x${size}.png" 2>/dev/null
    double=$((size * 2))
    sips -s format png -z $double $double "$ICON_SRC" \
         --out "$ICONSET/icon_${size}x${size}@2x.png" 2>/dev/null
  done

  iconutil -c icns "$ICONSET" -o "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
  rm -rf "$ICONSET"
  echo "   icon OK"
else
  echo "   (no icon source found — skipping)"
fi

# ── Info.plist ────────────────────────────────────────────────────────────
ICON_ENTRY=""
[ -f "$APP_BUNDLE/Contents/Resources/AppIcon.icns" ] && \
  ICON_ENTRY="<key>CFBundleIconFile</key><string>AppIcon</string>"

cat > "$APP_BUNDLE/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>        <string>${APP_NAME}</string>
  <key>CFBundleIdentifier</key>        <string>${BUNDLE_ID}</string>
  <key>CFBundleName</key>              <string>${APP_NAME}</string>
  <key>CFBundleDisplayName</key>       <string>BYOS</string>
  <key>CFBundleVersion</key>           <string>1</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundlePackageType</key>       <string>APPL</string>
  <key>NSPrincipalClass</key>          <string>NSApplication</string>
  <key>LSMinimumSystemVersion</key>    <string>14.0</string>
  <key>NSHighResolutionCapable</key>   <true/>
  <key>LSApplicationCategoryType</key> <string>public.app-category.productivity</string>
  ${ICON_ENTRY}
</dict>
</plist>
EOF

echo ""
echo "  ${APP_BUNDLE} built successfully"
echo ""
echo "  Run:     open ${APP_BUNDLE}"
echo "  Install: cp -R ${APP_BUNDLE} /Applications/"
