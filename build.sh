#!/usr/bin/env bash
# Builds PeekGlass.app (Release, signed with the project's team) into ./build and launches it.
set -euo pipefail
cd "$(dirname "$0")"

xcodebuild -project PeekGlass.xcodeproj -scheme PeekGlass -configuration Release -destination 'platform=macOS' \
  -derivedDataPath build/DerivedData -quiet build

APP="build/PeekGlass.app"
rm -rf "$APP"
ditto build/DerivedData/Build/Products/Release/PeekGlass.app "$APP"
echo "Built $APP"
[ "${NO_OPEN:-}" ] || open "$APP"
