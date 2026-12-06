#!/usr/bin/env bash
# Builds Speculo.app (ad-hoc signed) into ./build and launches it.
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release
BIN="$(swift build -c release --show-bin-path)/Speculo"

APP="build/Speculo.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Speculo"
cp Resources/Info.plist "$APP/Contents/Info.plist"
# Compile the Icon Composer icon: Assets.car for Liquid Glass, Speculo.icns for older macOS.
xcrun actool "$PWD/Resources/Speculo.icon" --compile "$PWD/$APP/Contents/Resources" --app-icon Speculo \
  --enable-on-demand-resources NO --development-region en --target-device mac --platform macosx \
  --minimum-deployment-target 14.0 --output-partial-info-plist "$(mktemp)" > /dev/null

codesign --force --sign - "$APP"
echo "Built $APP"
[ "${NO_OPEN:-}" ] || open "$APP"
