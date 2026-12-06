#!/usr/bin/env bash
# Builds ShowGlass.app (ad-hoc signed) into ./build and launches it.
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release
BIN="$(swift build -c release --show-bin-path)/ShowGlass"

APP="build/ShowGlass.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/ShowGlass"
# SwiftPM records the deployment target as the SDK version, and macOS then runs the app in
# its old-design compatibility mode. Record the real SDK so Liquid Glass controls appear.
xcrun vtool -set-build-version macos 27.0 "$(xcrun --show-sdk-version)" -replace \
  -output "$APP/Contents/MacOS/ShowGlass" "$APP/Contents/MacOS/ShowGlass"
cp Resources/Info.plist "$APP/Contents/Info.plist"
# Compile the Icon Composer icon: Assets.car for Liquid Glass, ShowGlass.icns for older macOS.
xcrun actool "$PWD/Resources/ShowGlass.icon" --compile "$PWD/$APP/Contents/Resources" --app-icon ShowGlass \
  --enable-on-demand-resources NO --development-region en --target-device mac --platform macosx \
  --minimum-deployment-target 27.0 --output-partial-info-plist "$(mktemp)" > /dev/null

# Sign with a stable identity when there is one: macOS ties the camera and microphone
# permission to the signature, and an ad-hoc signature changes with every build.
SIGN_ID="${SIGN_ID:-$(security find-identity -v -p codesigning | sed -n 's/.*"\(Apple Development: .*\)"/\1/p' | head -1)}"
codesign --force --sign "${SIGN_ID:--}" "$APP"
echo "Built $APP"
[ "${NO_OPEN:-}" ] || open "$APP"
