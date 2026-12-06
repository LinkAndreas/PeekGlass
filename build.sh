#!/usr/bin/env bash
# Builds ShowGlass.app (Release, signed with the project's team) into ./build and launches it.
set -euo pipefail
cd "$(dirname "$0")"

xcodebuild -project ShowGlass.xcodeproj -scheme ShowGlass -configuration Release -destination 'platform=macOS' \
  -derivedDataPath build/DerivedData -quiet build

APP="build/ShowGlass.app"
rm -rf "$APP"
ditto build/DerivedData/Build/Products/Release/ShowGlass.app "$APP"
echo "Built $APP"
[ "${NO_OPEN:-}" ] || open "$APP"
